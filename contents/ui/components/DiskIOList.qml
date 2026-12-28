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
    
    function getDiskioBytes(diskio) {
        if (diskio) {
            const bytesRead = diskio["read_bytes"]
            const bytesWrite = diskio["write_bytes"]
            const bytesReadFormatted = root.formatBytes(bytesRead)
            const bytesWriteFormatted = root.formatBytes(bytesWrite)
            return bytesReadFormatted + "/" + bytesWriteFormatted
        }
    }

    function getDiskioBytesTotal(diskio) {
        if (diskio) {
            const bytesRead = diskio["read_bytes_cumul"]
            const bytesWrite = diskio["write_bytes_cumul"]
            const bytesReadFormatted = root.formatBytes(bytesRead)
            const bytesWriteFormatted = root.formatBytes(bytesWrite)
            return bytesReadFormatted + "/" + bytesWriteFormatted
        }
    }

    function sortByKey(items, key, direction) {
        direction = direction || "asc";
    
        var factor = direction === "asc" ? 1 : -1;
    
        return items.slice().sort(function(a, b) {
            var x = a[key];
            var y = b[key];
    
            if (x < y) return -factor;
            if (x > y) return factor;
    
            return 0;
        });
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
                Layout.horizontalStretchFactor: 37
                PlasmaComponents.Label {
                    text: Shared.Strings.diskName
                    font.bold: true
                    font.pointSize: Kirigami.Theme.smallFont.pointSize
                }
            }
            Column {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                Layout.preferredWidth: 1
                Layout.horizontalStretchFactor: 30
                PlasmaComponents.Label {
                    text: Shared.Strings.readWriteBytes
                    font.bold: true
                    font.pointSize: Kirigami.Theme.smallFont.pointSize
                    QQC2.ToolTip.text: Shared.Strings.readWriteBytesExpanded
                    QQC2.ToolTip.visible: readWriteBytesHover.hovered

                    HoverHandler {
                        id: readWriteBytesHover
                        cursorShape: Qt.PointingHandCursor
                    }
                }
            }
            Column {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                Layout.preferredWidth: 1
                Layout.horizontalStretchFactor: 30
                PlasmaComponents.Label {
                    text: Shared.Strings.readWriteBytesTotal
                    font.bold: true
                    font.pointSize: Kirigami.Theme.smallFont.pointSize
                    QQC2.ToolTip.text: Shared.Strings.readWriteBytesTotalExpanded
                    QQC2.ToolTip.visible: readWriteBytesTotalHover.hovered

                    HoverHandler {
                        id: readWriteBytesTotalHover
                        cursorShape: Qt.PointingHandCursor
                    }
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
        id: diskiosPanel
        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(diskiosFlickable.contentHeight, 120)
        color: Kirigami.Theme.backgroundColor
        clip: true

        Flickable {
            id: diskiosFlickable
            anchors.fill: parent
            anchors.margins: 2

            clip: true
            contentWidth: width
            contentHeight: scrollColumn.height

            boundsBehavior: Flickable.StopAtBounds
            flickableDirection: Flickable.VerticalFlick
            QQC2.ScrollBar.vertical: QQC2.ScrollBar {
                id: diskiosScrollBar
                policy: QQC2.ScrollBar.AsNeeded
            }

            Column {
                id: scrollColumn
                width: diskiosFlickable.width
                height: implicitHeight

                Repeater {
                    id: diskiosList
                    model: (root.glancesData && root.glancesData.diskio ? root.sortByKey(root.glancesData.diskio, root.sortBy, root.sortDirection).slice(0, root.limit) : [])
                    delegate: RowLayout {
                        id: diskioItem
                        required property var modelData
                        x: 3
                        width: diskiosFlickable.width - 6
                        height: implicitHeight
                        Column {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.preferredWidth: 1
                            Layout.horizontalStretchFactor: 37
                            PlasmaComponents.Label {
                                id: diskioName
                                text: diskioItem.modelData && diskioItem.modelData["disk_name"] ? diskioItem.modelData["disk_name"] : ""
                                font.pointSize: Kirigami.Theme.smallFont.pointSize
                            }
                        }
                        Column {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.preferredWidth: 1
                            Layout.horizontalStretchFactor: 30
                            PlasmaComponents.Label {
                                id: readWriteBytes
                                text: (diskioItem.modelData && root.getDiskioBytes(diskioItem.modelData)) || ""
                                font.pointSize: Kirigami.Theme.smallFont.pointSize
                            }
                        }
                        Column {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.preferredWidth: 1
                            Layout.horizontalStretchFactor: 30
                            PlasmaComponents.Label {
                                text: (diskioItem.modelData && root.getDiskioBytesTotal(diskioItem.modelData)) || ""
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
