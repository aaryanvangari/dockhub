import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components 3.0 as PlasmaComponents
import org.kde.kirigami as Kirigami
import "../shared" as Shared

Item {
    id: root

    property var tooltipData: []
    property bool dataLoaded: false
    property bool hasServers: false
    property bool alternatingRows: true
    readonly property real padding: Kirigami.Units.smallSpacing

    readonly property var statuses: [
        { key: "running", label: "Running", shape: "●", color: Kirigami.Theme.backgroundColor.hsvValue < 0.5 ? "#6fe08a" : "#16833b" },
        { key: "stopped", label: "Stopped", shape: "■", color: Kirigami.Theme.backgroundColor.hsvValue < 0.5 ? "#ff7770" : "#c62828" },
        { key: "paused", label: "Paused", shape: "▲", color: Kirigami.Theme.backgroundColor.hsvValue < 0.5 ? "#ffc05c" : "#a85b00" },
        { key: "restarting", label: "Restarting", shape: "◆", color: Kirigami.Theme.backgroundColor.hsvValue < 0.5 ? "#74baff" : "#1769aa" },
        { key: "failed", label: "Failed", shape: "✖", color: Kirigami.Theme.backgroundColor.hsvValue < 0.5 ? "#ff9a55" : "#b34a00" }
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
                        PlasmaComponents.Label {
                            text: modelData.shape
                            color: modelData.color
                        }
                        PlasmaComponents.Label { text: modelData.label }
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
                        PlasmaComponents.Label {
                            text: modelData.shape
                            color: modelData.color
                        }
                        PlasmaComponents.Label { text: modelData.label }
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
                Layout.preferredWidth: 360
                implicitHeight: serverRow.implicitHeight + 6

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
                        Layout.preferredWidth: 150
                        text: serverTooltipRow.modelData.name
                        font.bold: true
                        elide: Text.ElideRight
                    }

                    Repeater {
                        model: root.statuses
                        delegate: PlasmaComponents.Label {
                            required property var modelData
                            Layout.preferredWidth: 40
                            text: modelData.shape + " " + serverTooltipRow.modelData[modelData.key]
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
            text: !root.hasServers
                ? Shared.Strings.noServersConfigured
                : root.dataLoaded
                    ? "No server statistics available"
                    : "Loading server statistics…"
            color: Kirigami.Theme.disabledTextColor
        }
    }
}
