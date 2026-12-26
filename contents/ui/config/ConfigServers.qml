pragma ComponentBehavior: Bound

import QtQuick
import "../IconNames.js" as IconNames
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.plasma.configuration
import org.kde.kirigami as Kirigami
import "../shared" as Shared

Kirigami.ScrollablePage {
    id: rootPage

    property alias cfg_servers: serializedServers.text
    property alias cfg_connectionType: serializedConnectionType.text

    // Settings owned by the General page.
    property int cfg_updateInterval: 30
    property int cfg_updateIntervalDefault: 30
    property string cfg_terminalProgram: "konsole"
    property string cfg_terminalProgramDefault: "konsole"
    property int cfg_serverOverviewRefreshInterval: 45
    property int cfg_serverOverviewRefreshIntervalDefault: 45
    property int cfg_tooltipRefreshInterval: 10
    property int cfg_tooltipRefreshIntervalDefault: 10
    property int cfg_compactBadgeFontSize: 9
    property int cfg_compactBadgeFontSizeDefault: 9
    property bool cfg_showCompactBadge: true
    property bool cfg_showCompactBadgeDefault: true
    property string cfg_compactBadgeStat1: "running"
    property string cfg_compactBadgeStat1Default: "running"
    property bool cfg_compactBadgeStat1Enabled: true
    property bool cfg_compactBadgeStat1EnabledDefault: true
    property string cfg_compactBadgeStat2: "stopped"
    property string cfg_compactBadgeStat2Default: "stopped"
    property bool cfg_compactBadgeStat2Enabled: true
    property bool cfg_compactBadgeStat2EnabledDefault: true
    property string cfg_compactBadgeStat3: "all"
    property string cfg_compactBadgeStat3Default: "all"
    property bool cfg_compactBadgeStat3Enabled: true
    property bool cfg_compactBadgeStat3EnabledDefault: true
    property int cfg_usageInterval: 5
    property int cfg_usageIntervalDefault: 5
    property int cfg_serverEntryColumns: 2
    property int cfg_serverEntryColumnsDefault: 2
    property bool cfg_showServerImages: false
    property bool cfg_showServerImagesDefault: false
    property bool cfg_showServerVolumes: false
    property bool cfg_showServerVolumesDefault: false
    property int cfg_containerLayout: 1
    property int cfg_containerLayoutDefault: 1
    property bool cfg_showDetailedMetadataRow: true
    property bool cfg_showDetailedMetadataRowDefault: true
    property int cfg_logSize: 1
    property int cfg_logSizeDefault: 1
    property int cfg_serverLayout: 0
    property int cfg_serverLayoutDefault: 0
    property string cfg_connectionTypeDefault: "[]"
    property string cfg_serversDefault: "[]"
    property int cfg_largeServerStatsInterval: 1
    property int cfg_largeServerStatsIntervalDefault: 120
    property int cfg_glancesUpdateInterval: 10
    property int cfg_glancesUpdateIntervalDefault: 10

    // Settings owned by the Colors page, accepted when Plasma initializes all pages.
    property string cfg_statusRunningLight: "#16833b"
    property string cfg_statusRunningDark: "#6fe08a"
    property string cfg_statusStoppedLight: "#c62828"
    property string cfg_statusStoppedDark: "#ff7770"
    property string cfg_statusPausedLight: "#a85b00"
    property string cfg_statusPausedDark: "#ffc05c"
    property string cfg_statusRestartingLight: "#1769aa"
    property string cfg_statusRestartingDark: "#74baff"
    property string cfg_statusFailedLight: "#b34a00"
    property string cfg_statusFailedDark: "#ff9a55"
    property string cfg_usageUsedColor: "#16833b"
    property string cfg_usageUnusedColor: "#b45309"
    property string cfg_logBadLight: "#c62828"
    property string cfg_logBadDark: "#ff7770"
    property string cfg_logWarnLight: "#c57b23"
    property string cfg_logWarnDark: "#ffc05c"
    property string cfg_logDimLight: "#1769aa"
    property string cfg_logDimDark: "#74baff"
    property string cfg_glancesResourceUtilizationColorLessThan50: "#4aba7a"
    property string cfg_glancesResourceUtilizationColorLessThan75: "#d6a500"
    property string cfg_glancesResourceUtilizationColorLessThan90: "#e87500"
    property string cfg_glancesResourceUtilizationColorGreaterThan90: "#da4453"
    property string cfg_glancesLoadColorLessThan_5: "#4aba7a"
    property string cfg_glancesLoadColorLessThan0_75: "#d6a500"
    property string cfg_glancesLoadColorLessThan1: "#e87500"
    property string cfg_glancesLoadColorGreaterThan1: "#da4453"
    
    property string cfg_statusRunningLightDefault: "#16833b"
    property string cfg_statusRunningDarkDefault: "#6fe08a"
    property string cfg_statusStoppedLightDefault: "#c62828"
    property string cfg_statusStoppedDarkDefault: "#ff7770"
    property string cfg_statusPausedLightDefault: "#a85b00"
    property string cfg_statusPausedDarkDefault: "#ffc05c"
    property string cfg_statusRestartingLightDefault: "#1769aa"
    property string cfg_statusRestartingDarkDefault: "#74baff"
    property string cfg_statusFailedLightDefault: "#b34a00"
    property string cfg_statusFailedDarkDefault: "#ff9a55"
    property string cfg_usageUsedColorDefault: "#16833b"
    property string cfg_usageUnusedColorDefault: "#b45309"
    property string cfg_logBadLightDefault: "#c62828"
    property string cfg_logBadDarkDefault: "#ff7770"
    property string cfg_logWarnLightDefault: "#c57b23"
    property string cfg_logWarnDarkDefault: "#ffc05c"
    property string cfg_logDimLightDefault: "#1769aa"
    property string cfg_logDimDarkDefault: "#74baff"
    property string cfg_glancesResourceUtilizationColorLessThan50Default: "#4aba7a"
    property string cfg_glancesResourceUtilizationColorLessThan75Default: "#d6a500"
    property string cfg_glancesResourceUtilizationColorLessThan90Default: "#e87500"
    property string cfg_glancesResourceUtilizationColorGreaterThan90Default: "#da4453"
    property string cfg_glancesLoadColorLessThan_5Default: "#4aba7a"
    property string cfg_glancesLoadColorLessThan0_75Default: "#d6a500"
    property string cfg_glancesLoadColorLessThan1Default: "#e87500"
    property string cfg_glancesLoadColorGreaterThan1Default: "#da4453"

    readonly property string serversLabel: i18n("Servers")
    readonly property string serverLabel: i18n("Server")
    readonly property string nameLabel: i18n("Name")
    readonly property string hostUrlLabel: i18n("Host URL")
    readonly property string socketPathLabel: i18n("Unix Socket Path")
    readonly property string exampleProduction: i18n("For example, Production")
    readonly property string connectionTypeLabel: i18n("Connection Type")
    readonly property string enabledLabel: i18n("Enabled")
    readonly property string deleteServerTooltip: i18n("Delete server")
    readonly property string addServerLabel: i18n("Add Server")
    readonly property string connectionHttp: i18n("HTTP / TCP")
    readonly property string connectionSocket: i18n("Unix Socket")

    readonly property string connectionSsh: i18n("SSH")
    readonly property string sshHostLabel: i18n("SSH Host")
    readonly property string sshPortLabel: i18n("SSH Port")
    readonly property string sshUserLabel: i18n("SSH Username")
    readonly property string sshIdentityFileLabel: i18n("SSH Identity File")
    readonly property string sshSocketPathLabel: i18n("Remote Docker Socket")

    function serverNumber(number) {
        return serverLabel + " " + String(number);
    }

    function loadServers() {
        serversModel.clear();

        try {
            const serverEntries = JSON.parse(serializedServers.text || "[]");
            const connEntries = JSON.parse(serializedConnectionType.text || "[]");
            const maxLen = Math.max(serverEntries.length, connEntries.length);

            for (let i = 0; i < maxLen; ++i) {
                serversModel.append({
                    name: (serverEntries[i] || {}).name || "",
                    host: (serverEntries[i] || {}).host || "",
                    active: (serverEntries[i] || {}).enabled !== false,
                    connectionType: (connEntries[i] || {}).connectionType || "http",
                
                    sshHost: (connEntries[i] || {}).sshHost || "",
                    sshPort: Number((connEntries[i] || {}).sshPort) || 22,
                    sshUser: (connEntries[i] || {}).sshUser || "",
                    sshIdentityFile: (connEntries[i] || {}).sshIdentityFile || "",
                    sshSocketPath: (connEntries[i] || {}).sshSocketPath || "",
                    glancesEnabled: (serverEntries[i] || {}).glancesEnabled === true,
                    glancesUrl: (serverEntries[i] || {}).glancesUrl || ""
                });
            }
        } catch (e) {
            // An invalid saved value starts with an empty editable list.
        }
    }

    function saveServers() {
        const serverEntries = [];
        const connEntries = [];

        for (let i = 0; i < serversModel.count; ++i) {
            const entry = serversModel.get(i);

            serverEntries.push({
                name: entry.name,
                host: entry.host,
                enabled: entry.active,
                glancesEnabled: entry.glancesEnabled,
                glancesUrl: String(entry.glancesUrl || "").replace(/\/+$/, "")
            });

            connEntries.push({
                connectionType: entry.connectionType || "http",
            
                sshHost: entry.sshHost,
                sshPort: entry.sshPort,
                sshUser: entry.sshUser,
                sshIdentityFile: entry.sshIdentityFile,
                sshSocketPath: entry.sshSocketPath
            });
        }

        serializedServers.text = JSON.stringify(serverEntries);
        serializedConnectionType.text = JSON.stringify(connEntries);
    }

    ListModel {
        id: serversModel
    }

    // Keep the delegate in the page's component context.
    // This allows it to access rootPage and serversModel directly.
    Component {
        id: serverDelegateComponent

        ColumnLayout {
            id: serverDelegate

            required property int index
            required property string name
            required property string host
            required property string connectionType
            required property bool active

            required property string sshHost
            required property int sshPort
            required property string sshUser
            required property string sshIdentityFile
            required property string sshSocketPath
            required property bool glancesEnabled
            required property string glancesUrl

            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing

            QQC2.Label {
                text: rootPage.serverNumber(serverDelegate.index + 1)
                font.bold: true
            }

            // First row: Name and connection type.
            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    QQC2.Label {
                        text: rootPage.nameLabel
                    }

                    QQC2.TextField {
                        Layout.fillWidth: true
                        placeholderText: rootPage.exampleProduction
                        text: serverDelegate.name

                        onTextEdited: {
                            serversModel.setProperty(serverDelegate.index, "name", text);
                            rootPage.saveServers();
                        }
                    }
                }

                ColumnLayout {
                    Layout.preferredWidth: 180
                    spacing: 2

                    QQC2.Label {
                        text: rootPage.connectionTypeLabel
                    }

                    QQC2.ComboBox {
                        Layout.fillWidth: true

                        model: [
                            rootPage.connectionHttp,
                            rootPage.connectionSocket,
                            rootPage.connectionSsh
                        ]
                        
                        currentIndex: {
                            switch (serverDelegate.connectionType) {
                            case "socket":
                                return 1;
                            case "ssh":
                                return 2;
                            default:
                                return 0;
                            }
                        }
                        
                        onActivated: function(comboIndex) {
                            const types = ["http", "socket", "ssh"];
                        
                            serversModel.setProperty(
                                serverDelegate.index,
                                "connectionType",
                                types[comboIndex]
                            );
                        
                            rootPage.saveServers();
                        }
                    }
                }
            }

            // HTTP / Unix socket connection details.
            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing
                visible: serverDelegate.connectionType !== "ssh"
            
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
            
                    QQC2.Label {
                        text: serverDelegate.connectionType === "socket"
                              ? rootPage.socketPathLabel
                              : rootPage.hostUrlLabel
                    }
            
                    QQC2.TextField {
                        Layout.fillWidth: true
            
                        placeholderText: serverDelegate.connectionType === "socket"
                                         ? "/run/user/1000/docker.sock"
                                         : "http://host:2375"
            
                        text: serverDelegate.host
            
                        inputMethodHints: serverDelegate.connectionType === "http"
                                          ? Qt.ImhUrlCharactersOnly
                                          : Qt.ImhNone
            
                        onTextEdited: {
                            serversModel.setProperty(serverDelegate.index, "host", text);
                            rootPage.saveServers();
                        }
                    }
                }
            }
            
            // SSH host and port.
            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing
                visible: serverDelegate.connectionType === "ssh"
            
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
            
                    QQC2.Label {
                        text: rootPage.sshHostLabel
                    }
            
                    QQC2.TextField {
                        Layout.fillWidth: true
                        placeholderText: "Server Name or IP"
                        text: serverDelegate.sshHost
            
                        onTextEdited: {
                            serversModel.setProperty(serverDelegate.index, "sshHost", text);
                            rootPage.saveServers();
                        }
                    }
                }
            
                ColumnLayout {
                    Layout.preferredWidth: 100
                    spacing: 2
            
                    QQC2.Label {
                        text: rootPage.sshPortLabel
                    }
            
                    QQC2.SpinBox {
                        Layout.fillWidth: true
                        from: 1
                        to: 65535
                        value: serverDelegate.sshPort
            
                        onValueModified: {
                            serversModel.setProperty(serverDelegate.index, "sshPort", value);
                            rootPage.saveServers();
                        }
                    }
                }
            }
            
            // SSH username and identity file.
            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing
                visible: serverDelegate.connectionType === "ssh"
            
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
            
                    QQC2.Label {
                        text: rootPage.sshUserLabel
                    }
            
                    QQC2.TextField {
                        Layout.fillWidth: true
                        placeholderText: "john"
                        text: serverDelegate.sshUser
            
                        onTextEdited: {
                            serversModel.setProperty(serverDelegate.index, "sshUser", text);
                            rootPage.saveServers();
                        }
                    }
                }
            
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
            
                    QQC2.Label {
                        text: rootPage.sshIdentityFileLabel
                    }
            
                    QQC2.TextField {
                        Layout.fillWidth: true
                        placeholderText: "~/.ssh/id_ed25519"
                        text: serverDelegate.sshIdentityFile
            
                        onTextEdited: {
                            serversModel.setProperty(
                                serverDelegate.index,
                                "sshIdentityFile",
                                text
                            );
                            rootPage.saveServers();
                        }
                    }
                }
            }
            
            // Remote Docker socket.
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2
                visible: serverDelegate.connectionType === "ssh"
            
                QQC2.Label {
                    text: rootPage.sshSocketPathLabel
                }
            
                QQC2.TextField {
                    Layout.fillWidth: true
                    placeholderText: "/var/run/docker.sock"
                    text: serverDelegate.sshSocketPath
            
                    onTextEdited: {
                        serversModel.setProperty(
                            serverDelegate.index,
                            "sshSocketPath",
                            text
                        );
                        rootPage.saveServers();
                    }
                }
            }
            
            // Common server controls.
            Kirigami.Heading {
                Layout.fillWidth: true
                text: Shared.Strings.glances
                level: 3
            }

            QQC2.CheckBox {
                text: Shared.Strings.enableGlances
                checked: serverDelegate.glancesEnabled
                onToggled: {
                    serversModel.setProperty(serverDelegate.index, "glancesEnabled", checked);
                    rootPage.saveServers();
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2
                QQC2.Label { text: Shared.Strings.glancesUrl }
                QQC2.TextField {
                    Layout.fillWidth: true
                    enabled: serverDelegate.glancesEnabled
                    placeholderText: "http://host:61208"
                    text: serverDelegate.glancesUrl
                    inputMethodHints: Qt.ImhUrlCharactersOnly
                    onTextEdited: {
                        serversModel.setProperty(serverDelegate.index, "glancesUrl", text);
                        rootPage.saveServers();
                    }
                }
                QQC2.Label {
                    visible: serverDelegate.glancesEnabled && serverDelegate.glancesUrl.trim() === ""
                    text: Shared.Strings.glancesUrlRequired
                    color: Kirigami.Theme.negativeTextColor
                }
            }

            // Common server controls.
            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing
            
                Item {
                    Layout.fillWidth: true
                }
            
                QQC2.CheckBox {
                    text: rootPage.enabledLabel
                    checked: serverDelegate.active
                    Layout.alignment: Qt.AlignVCenter
            
                    onToggled: {
                        serversModel.setProperty(serverDelegate.index, "active", checked);
                        rootPage.saveServers();
                    }
                }
            
                QQC2.ToolButton {
                    icon.name: IconNames.remove
                    display: QQC2.AbstractButton.IconOnly
                    Layout.alignment: Qt.AlignVCenter
            
                    QQC2.ToolTip.text: rootPage.deleteServerTooltip
                    QQC2.ToolTip.visible: hovered
            
                    onClicked: {
                        serversModel.remove(serverDelegate.index);
                        rootPage.saveServers();
                    }
                }
            }

            Kirigami.Separator {
                Layout.fillWidth: true
                Layout.topMargin: Kirigami.Units.smallSpacing
                Layout.bottomMargin: Kirigami.Units.smallSpacing
            }
        }
    }

    // KConfig-backed properties used by Plasma's configuration dialog.
    QQC2.TextField {
        id: serializedServers
        visible: false
    }

    QQC2.TextField {
        id: serializedConnectionType
        visible: false
    }

    Component.onCompleted: loadServers()

    ColumnLayout {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.right: parent.right

        spacing: Kirigami.Units.largeSpacing

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.mediumSpacing

            Kirigami.Heading {
                text: rootPage.serversLabel
                level: 2
            }

            Kirigami.Separator {
                Layout.fillWidth: true
            }

            Repeater {
                model: serversModel
                delegate: serverDelegateComponent
            }
        }

        QQC2.Button {
            text: rootPage.addServerLabel
            icon.name: IconNames.add
            Layout.alignment: Qt.AlignLeft

            onClicked: {
                serversModel.append({
                    name: "",
                    host: "",
                    connectionType: "http",
                    active: true,
                
                    sshHost: "",
                    sshPort: 22,
                    sshUser: "",
                    sshIdentityFile: "",
                    sshSocketPath: ""
                });

                rootPage.saveServers();
            }
        }
    }
}
