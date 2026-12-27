pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components 3.0 as PlasmaComponents
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import QtQuick.Controls as QQC2
import "../shared" as Shared

ColumnLayout {
    id: root
    spacing: 0
    Layout.fillWidth: true
    Layout.fillHeight: true

    property var glancesData
    property string sortBy
    property string sortDirection
    property int limit
    property var clipboard

    function formatBytes(bytes) {
        if (bytes === undefined || bytes === null || isNaN(Number(bytes)))
            return "—";
        let value = Number(bytes), unit = "B";
        if (value >= 1000) {
            value /= 1000;
            unit = "kB";
        }
        if (value >= 1000) {
            value /= 1000;
            unit = "MB";
        }
        if (value >= 1000) {
            value /= 1000;
            unit = "GB";
        }
        let formatted = value.toFixed(0);
        return formatted + " " + unit;
    }

    function getGlancesProcessItem(process, item) {
        if (["name", "pid", "cpu_percent", "cmdline"].includes(item)) {
            return process[item];
        } else if (item === "memory_percent") {
            return process["memory_percent"].toFixed(1);
        } else if (item === "rss") {
            return root.formatBytes(process["rss"]);
        }
    }

    function getGlancesProcesses(processes, sortBy, limit, direction) {
        if (processes) {
            if (sortBy === "cpu") {
                if (direction === "ascending")
                    return processes.sort((a, b) => Number(a.cpu_percent) - Number(b.cpu_percent)).slice(0, limit);
                else if (direction === "descending")
                    return processes.sort((a, b) => Number(b.cpu_percent) - Number(a.cpu_percent)).slice(0, limit);
            } else if (sortBy === "memory") {
                if (direction === "ascending")
                    return processes.sort((a, b) => Number(a.rss) - Number(b.rss)).slice(0, limit);
                else if (direction === "descending")
                    return processes.sort((a, b) => Number(b.rss) - Number(a.rss)).slice(0, limit);
            } else
                processes.slice(0, limit);
        }
    }

    Rectangle {
        id: headerBar
        Layout.fillWidth: true
        Layout.preferredHeight: header.height
        color: Kirigami.Theme.backgroundColor

        RowLayout {
            id: header
            x: 3
            width: parent.width - 6
            height: implicitHeight
            Column {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                Layout.preferredWidth: 1
                Layout.horizontalStretchFactor: 20
                PlasmaComponents.Label {
                    text: Shared.Strings.pid
                    font.bold: true
                    font.pointSize: Kirigami.Theme.smallFont.pointSize
                }
            }
            Column {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                Layout.preferredWidth: 1
                Layout.horizontalStretchFactor: 45
                PlasmaComponents.Label {
                    text: Shared.Strings.processName
                    font.bold: true
                    font.pointSize: Kirigami.Theme.smallFont.pointSize
                }
            }
            Column {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                Layout.preferredWidth: 1
                Layout.horizontalStretchFactor: 10
                PlasmaComponents.Label {
                    text: Shared.Strings.cpuPercent
                    font.bold: true
                    font.pointSize: Kirigami.Theme.smallFont.pointSize
                }
            }
            Column {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                Layout.preferredWidth: 1
                Layout.horizontalStretchFactor: 20
                PlasmaComponents.Label {
                    text: Shared.Strings.memory
                    font.bold: true
                    font.pointSize: Kirigami.Theme.smallFont.pointSize
                }
            }
            Item {
                Layout.fillWidth: true
                Layout.horizontalStretchFactor: 3
            }
        }
    }

    Rectangle {
        id: divider
        Layout.fillWidth: true
        Layout.preferredHeight: 1
        color: Qt.alpha(Kirigami.Theme.textColor, 0.25)
    }

    Rectangle {
        id: processesPanel
        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(processesFlickable.contentHeight, 120)
        color: Kirigami.Theme.backgroundColor
        clip: true

        Flickable {
            id: processesFlickable
            anchors.fill: parent
            anchors.margins: 2

            clip: true
            contentWidth: width
            contentHeight: scrollColumn.height

            boundsBehavior: Flickable.StopAtBounds
            flickableDirection: Flickable.VerticalFlick
            QQC2.ScrollBar.vertical: QQC2.ScrollBar {
                id: processesScrollBar
                policy: QQC2.ScrollBar.AsNeeded
            }

            Column {
                id: scrollColumn
                width: processesFlickable.width
                height: implicitHeight

                Repeater {
                    id: processesList
                    model: root.getGlancesProcesses(root.glancesData.processes, root.sortBy, root.limit, root.sortDirection)
                    delegate: RowLayout {
                        id: processItem
                        required property var modelData
                        x: 3
                        width: processesFlickable.width - 6
                        height: implicitHeight
                        Column {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.preferredWidth: 1
                            Layout.horizontalStretchFactor: 20
                            PlasmaComponents.Label {
                                text: processItem.modelData && root.getGlancesProcessItem(processItem.modelData, "pid")
                                font.pointSize: Kirigami.Theme.smallFont.pointSize
                            }
                        }
                        Column {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.preferredWidth: 1
                            Layout.horizontalStretchFactor: 45
                            PlasmaComponents.Label {
                                id: processName
                                text: processItem.modelData && root.getGlancesProcessItem(processItem.modelData, "name")
                                font.pointSize: Kirigami.Theme.smallFont.pointSize
                                font.underline: processNameHover.hovered

                                HoverHandler {
                                    id: processNameHover
                                    cursorShape: Qt.PointingHandCursor
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    acceptedButtons: Qt.LeftButton
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        const cmdline = (processItem.modelData && root.getGlancesProcessItem(processItem.modelData, "cmdline")) || "";
                                        if (root.clipboard) {
                                            root.clipboard.content = cmdline;
                                        } 
                                    }
                                }

                                Accessible.role: Accessible.Link
                                Accessible.name: processItem.modelData && root.getGlancesProcessItem(processItem.modelData, "cmdline")
                                QQC2.ToolTip.text: processItem.modelData && root.getGlancesProcessItem(processItem.modelData, "cmdline")
                                QQC2.ToolTip.visible: processNameHover.hovered
                                QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                            }
                        }
                        Column {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.preferredWidth: 1
                            Layout.horizontalStretchFactor: 10
                            PlasmaComponents.Label {
                                text: processItem.modelData && root.getGlancesProcessItem(processItem.modelData, "cpu_percent")
                                font.pointSize: Kirigami.Theme.smallFont.pointSize
                            }
                        }
                        Column {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.preferredWidth: 1
                            Layout.horizontalStretchFactor: 20
                            PlasmaComponents.Label {
                                text: processItem.modelData && root.getGlancesProcessItem(processItem.modelData, "rss")
                                font.pointSize: Kirigami.Theme.smallFont.pointSize
                            }
                        }
                        Item {
                            Layout.fillWidth: true
                            Layout.horizontalStretchFactor: 3
                        }
                    }
                }
            }
        }
    }
}
