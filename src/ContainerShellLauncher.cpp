#include "ContainerShellLauncher.h"

#include <QProcess>
#include <QDir>
#include <QRegularExpression>
#include <QNetworkReply>
#include <QNetworkRequest>
#include <QUrl>

namespace {
const QString ShellSelectionCommand =
    QStringLiteral("docker_cli() { "
                   "if [ -n \"$DOCKHUB_DOCKER_HOST\" ]; then "
                   "docker --host \"$DOCKHUB_DOCKER_HOST\" \"$@\"; "
                   "else docker \"$@\"; fi; }; "
                   "if docker_cli exec \"$1\" sh -c 'command -v bash' >/dev/null 2>&1; then "
                   "docker_cli exec -it \"$1\" bash; "
                   "elif docker_cli exec \"$1\" /bin/bash -c true >/dev/null 2>&1; then "
                   "docker_cli exec -it \"$1\" /bin/bash; "
                   "else docker_cli exec -it \"$1\" sh; fi");

QString shellQuote(const QString& value) {
    QString quoted = value;
    quoted.replace(QLatin1Char('\''), QStringLiteral("'\\''"));
    return QStringLiteral("'") + quoted + QStringLiteral("'");
}
} // namespace

ContainerShellLauncher::ContainerShellLauncher(QObject* parent)
    : QObject(parent), m_networkAccessManager() {}

bool ContainerShellLauncher::open(const QString& containerId, const QVariantMap& server,
                                  const QString& terminalProgram) {
    const QString id = containerId.trimmed();
    QStringList terminalCommand =
        QProcess::splitCommand(terminalProgram.trimmed().isEmpty() ? QStringLiteral("konsole")
                                                                   : terminalProgram.trimmed());
    if (id.isEmpty() || !QRegularExpression(QStringLiteral("^[a-fA-F0-9]+$")).match(id).hasMatch())
        return false;
    if (terminalCommand.isEmpty())
        return false;

    const QString terminal = terminalCommand.takeFirst();

    if (server.value(QStringLiteral("connectionType")).toString() == QStringLiteral("ssh")) {
        const QString host = server.value(QStringLiteral("sshHost")).toString().trimmed();
        const int port = server.value(QStringLiteral("sshPort"), 22).toInt();
        if (host.isEmpty() || port < 1 || port > 65535 || host.startsWith(QLatin1Char('-')))
            return false;

        QStringList arguments = terminalCommand;
        arguments << QStringLiteral("-e") << QStringLiteral("ssh") << QStringLiteral("-t");
        if (port != 22) {
            arguments << QStringLiteral("-p") << QString::number(port);
        }
        const QString user = server.value(QStringLiteral("sshUser")).toString().trimmed();
        if (!user.isEmpty()) {
            arguments << QStringLiteral("-l") << user;
        }
        QString identity = server.value(QStringLiteral("sshIdentityFile")).toString().trimmed();
        if (identity == QStringLiteral("~")) {
            identity = QDir::homePath();
        } else if (identity.startsWith(QStringLiteral("~/"))) {
            identity = QDir::home().filePath(identity.mid(2));
        }
        if (!identity.isEmpty()) {
            arguments << QStringLiteral("-i") << identity;
        }
        const QString remoteShellCommand =
            QStringLiteral("sh -c %1 dockhub %2").arg(shellQuote(ShellSelectionCommand), id);
        arguments << QStringLiteral("--") << host << remoteShellCommand;
        return QProcess::startDetached(terminal, arguments);
    }

    const QString connectionType = server.value(QStringLiteral("connectionType")).toString();
    if (connectionType == QStringLiteral("http")) {
        QUrl endpoint(server.value(QStringLiteral("url")).toString());
        if (!endpoint.isValid() ||
            endpoint.scheme().compare(QStringLiteral("http"), Qt::CaseInsensitive) != 0 ||
            endpoint.host().isEmpty() ||
            (endpoint.path().isEmpty() == false && endpoint.path() != QStringLiteral("/")) ||
            !endpoint.userInfo().isEmpty() || !endpoint.query().isEmpty() ||
            !endpoint.fragment().isEmpty()) {
            return false;
        }

        endpoint.setScheme(QStringLiteral("tcp"));
        endpoint.setPath(QString());
        const QString dockerHost =
            QStringLiteral("DOCKHUB_DOCKER_HOST=%1").arg(endpoint.toString(QUrl::FullyEncoded));
        const QStringList terminalArguments =
            terminalCommand + QStringList{QStringLiteral("-e"),
                                          QStringLiteral("env"),
                                          dockerHost,
                                          QStringLiteral("/bin/sh"),
                                          QStringLiteral("-c"),
                                          ShellSelectionCommand,
                                          QStringLiteral("dockhub"),
                                          id};

        // A malformed POST has no side effects. The socket-proxy checks EXEC and
        // POST access before the Docker API parses the body, so a 403 identifies
        // an authorization block without starting a terminal that immediately exits.
        QUrl probeUrl(server.value(QStringLiteral("url")).toString());
        probeUrl.setPath(QStringLiteral("/containers/%1/exec").arg(id));
        QNetworkRequest request(probeUrl);
        request.setHeader(QNetworkRequest::ContentTypeHeader, QStringLiteral("application/json"));
        QNetworkReply* reply = m_networkAccessManager.sendCustomRequest(
            request, QByteArrayLiteral("POST"), QByteArrayLiteral("{"));
        connect(
            reply, &QNetworkReply::finished, this, [this, reply, terminal, terminalArguments]() {
                const int status =
                    reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
                const QString response = QString::fromUtf8(reply->readAll()).trimmed();
                const QString transportError = reply->errorString();
                reply->deleteLater();

                // Docker rejects the malformed JSON with 400 when the request
                // passes through the proxy. A proxy authorization denial is 403.
                if (status != 400) {
                    emit shellError(status, response.isEmpty() ? transportError : response);
                    return;
                }

                if (!QProcess::startDetached(terminal, terminalArguments)) {
                    emit shellError(0, QStringLiteral("Could not start the configured terminal: %1")
                                           .arg(terminal));
                }
            });
        return true;
    }

    if (connectionType != QStringLiteral("socket"))
        return false;

    return QProcess::startDetached(
        terminal, terminalCommand + QStringList{QStringLiteral("-e"), QStringLiteral("/bin/sh"),
                                                QStringLiteral("-c"), ShellSelectionCommand,
                                                QStringLiteral("dockhub"), id});
}
