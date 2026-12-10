import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components 3.0 as PlasmaComponents
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import "../shared" as Shared
import "../IconNames.js" as IconNames

Item {
    id: root

    property var tooltipData: []
    property bool dataLoaded: false
    property bool hasServers: false
    property bool alternatingRows: true
    readonly property real padding: Kirigami.Units.smallSpacing
    readonly property int statusIconSize: Kirigami.Units.gridUnit * 0.8
    readonly property int statusColumnWidth: 32
    readonly property int rowWidth: 320
    readonly property int serverWidth: 150
    readonly property bool darkTheme: Kirigami.Theme.backgroundColor.hsvValue < 0.5
    readonly property string themeSuffix: darkTheme ? "Dark" : "Light"

    readonly property var statuses: [
        {
            key: "running",
            label: Shared.Strings.running,
            icon: IconNames.running,
            color: Plasmoid.configuration["statusRunning" + root.themeSuffix] || (root.darkTheme ? "#6fe08a" : "#16833b")
        },
        {
            key: "stopped",
            label: Shared.Strings.stopped,
            icon: IconNames.stopped,
            color: Plasmoid.configuration["statusStopped" + root.themeSuffix] || (root.darkTheme ? "#ff7770" : "#c62828")
        },
        {
            key: "paused",
            label: Shared.Strings.paused,
            icon: IconNames.paused,
            color: Plasmoid.configuration["statusPaused" + root.themeSuffix] || (root.darkTheme ? "#ffc05c" : "#a85b00")
        },
        {
            key: "restarting",
            label: Shared.Strings.restarting,
            icon: IconNames.restarting,
            color: Plasmoid.configuration["statusRestarting" + root.themeSuffix] || (root.darkTheme ? "#74baff" : "#1769aa")
        },
        {
            key: "failed",
            label: Shared.Strings.failed,
            icon: IconNames.failed,
            color: Plasmoid.configuration["statusFailed" + root.themeSuffix] || (root.darkTheme ? "#ff9a55" : "#b34a00")
        }
    ]

    implicitWidth: tooltipContent.implicitWidth + padding * 2
    implicitHeight: tooltipContent.implicitHeight + padding * 2

    ColumnLayout {
        id: tooltipContent
        x: root.padding
        y: root.padding
        width: implicitWidth
        height: implicitHeight
        spacing: Kirigami.Units.smallSpacing

        PlasmaComponents.Label {
            Layout.fillWidth: true
            text: Shared.Strings.dockhub
            font.bold: true
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing / 2

            RowLayout {
                spacing: Kirigami.Units.largeSpacing
                Repeater {
                    model: root.statuses.slice(0, 3)
                    delegate: RowLayout {
                        required property var modelData
                        spacing: Kirigami.Units.smallSpacing / 2
                        Kirigami.Icon {
                            Layout.preferredWidth: root.statusIconSize
                            Layout.preferredHeight: root.statusIconSize
                            source: modelData.icon
                            color: modelData.color
                            implicitWidth: root.statusIconSize
                            implicitHeight: root.statusIconSize
                        }
                        PlasmaComponents.Label {
                            text: modelData.label
                        }
                    }
                }
            }

            RowLayout {
                spacing: Kirigami.Units.largeSpacing
                Repeater {
                    model: root.statuses.slice(3, 5)
                    delegate: RowLayout {
                        required property var modelData
                        spacing: Kirigami.Units.smallSpacing / 2
                        Kirigami.Icon {
                            Layout.preferredWidth: root.statusIconSize
                            Layout.preferredHeight: root.statusIconSize
                            source: modelData.icon
                            color: modelData.color
                            implicitWidth: root.statusIconSize
                            implicitHeight: root.statusIconSize
                        }
                        PlasmaComponents.Label {
                            text: modelData.label
                        }
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.preferredWidth: root.rowWidth
            spacing: 0
            visible: root.hasServers

            PlasmaComponents.Label {
                Layout.preferredWidth: root.serverWidth
                text: Shared.Strings.servers
                font.bold: true
            }

            Repeater {
                model: root.statuses
                delegate: Item {
                    required property var modelData
                    Layout.preferredWidth: root.statusColumnWidth
                    Layout.preferredHeight: root.statusIconSize

                    Kirigami.Icon {
                        anchors.centerIn: parent
                        width: root.statusIconSize
                        height: root.statusIconSize
                        source: modelData.icon
                        color: modelData.color
                    }
                }
            }
        }

        Repeater {
            model: root.dataLoaded ? root.tooltipData : []
            delegate: Item {
                id: serverTooltipRow
                required property var modelData
                required property int index
                Layout.fillWidth: true
                Layout.preferredWidth: root.rowWidth
                implicitHeight: serverRow.implicitHeight + 2

                Rectangle {
                    anchors.fill: parent
                    // color: root.alternatingRows && serverTooltipRow.index % 2 === 1
                    //     ? Kirigami.Theme.alternateBackgroundColor : "transparent"
                    color: "transparent"
                    radius: 2
                }

                RowLayout {
                    id: serverRow
                    anchors.fill: parent
                    anchors.leftMargin: Kirigami.Units.smallSpacing
                    anchors.rightMargin: Kirigami.Units.smallSpacing
                    spacing: 0

                    PlasmaComponents.Label {
                        Layout.preferredWidth: root.serverWidth
                        text: serverTooltipRow.modelData.name
                        font.bold: true
                        elide: Text.ElideRight
                    }

                    Repeater {
                        model: root.statuses
                        delegate: PlasmaComponents.Label {
                            required property var modelData
                            Layout.preferredWidth: root.statusColumnWidth
                            text: serverTooltipRow.modelData[modelData.key]
                            color: modelData.color
                            horizontalAlignment: Text.AlignHCenter
                        }
                    }
                }
            }
        }

        PlasmaComponents.Label {
            Layout.fillWidth: true
            visible: !root.hasServers || !root.dataLoaded || root.tooltipData.length === 0
            text: !root.hasServers ? Shared.Strings.noServersConfigured : root.dataLoaded ? Shared.Strings.noServerStatistics : Shared.Strings.loadingServerStatistics
            color: Kirigami.Theme.disabledTextColor
        }
    }
}
