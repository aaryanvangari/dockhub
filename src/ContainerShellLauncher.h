#pragma once

#include <QObject>
#include <QNetworkAccessManager>
#include <QString>
#include <QVariantMap>
#include <QtQml/qqmlregistration.h>

class ContainerShellLauncher : public QObject {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit ContainerShellLauncher(QObject* parent = nullptr);

    Q_INVOKABLE bool open(const QString& containerId, const QVariantMap& server,
                          const QString& terminalProgram);

  signals:
    void shellError(int httpStatus, const QString& message);

  private:
    QNetworkAccessManager m_networkAccessManager;
};
