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
    
    function getNetworkBytes(network) {
        if (network) {
            const bytesReceived = network["bytes_recv"]
            const bytesSent = network["bytes_sent"]
            const bytesReceivedFormatted = root.formatBytes(bytesReceived)
            const bytesSentFormatted = root.formatBytes(bytesSent)
            return bytesReceivedFormatted + "/" + bytesSentFormatted
        }
    }

    function getNetworkBytesTotal(network) {
        if (network) {
            const bytesReceived = network["bytes_recv_cumul"]
            const bytesSent = network["bytes_sent_cumul"]
            const bytesReceivedFormatted = root.formatBytes(bytesReceived)
            const bytesSentFormatted = root.formatBytes(bytesSent)
            return bytesReceivedFormatted + "/" + bytesSentFormatted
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
                    text: Shared.Strings.interfaceName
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
                    text: Shared.Strings.receivedSentBytes
                    font.bold: true
                    font.pointSize: Kirigami.Theme.smallFont.pointSize
                    QQC2.ToolTip.text: Shared.Strings.receivedSentBytesExpanded
                    QQC2.ToolTip.visible: receivedSentBytesHover.hovered

                    HoverHandler {
                        id: receivedSentBytesHover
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
                    text: Shared.Strings.receivedSentBytesTotal
                    font.bold: true
                    font.pointSize: Kirigami.Theme.smallFont.pointSize
                    QQC2.ToolTip.text: Shared.Strings.receivedSentBytesTotalExpanded
                    QQC2.ToolTip.visible: receivedSentBytesTotalHover.hovered

                    HoverHandler {
                        id: receivedSentBytesTotalHover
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
        id: networksPanel
        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(networksFlickable.contentHeight, 120)
        color: Kirigami.Theme.backgroundColor
        clip: true

        Flickable {
            id: networksFlickable
            anchors.fill: parent
            anchors.margins: 2

            clip: true
            contentWidth: width
            contentHeight: scrollColumn.height

            boundsBehavior: Flickable.StopAtBounds
            flickableDirection: Flickable.VerticalFlick
            QQC2.ScrollBar.vertical: QQC2.ScrollBar {
                id: networksScrollBar
                policy: QQC2.ScrollBar.AsNeeded
            }

            Column {
                id: scrollColumn
                width: networksFlickable.width
                height: implicitHeight

                Repeater {
                    id: networksList
                    model: (root.glancesData && root.glancesData.networks ? root.sortByKey(root.glancesData.networks, root.sortBy, root.sortDirection).slice(0, root.limit) : [])
                    delegate: RowLayout {
                        id: networkItem
                        required property var modelData
                        x: 3
                        width: networksFlickable.width - 6
                        height: implicitHeight
                        RowLayout {
                            Layout.horizontalStretchFactor: 37
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.preferredWidth: 1
                            Rectangle {
                                Layout.preferredWidth: 7
                                Layout.preferredHeight: 7
                                radius: width / 2
                                color: networkItem.modelData && networkItem.modelData["is_up"] ? Kirigami.Theme.positiveTextColor : Kirigami.Theme.negativeTextColor
                            }
                            Column {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                Layout.preferredWidth: 1
                                PlasmaComponents.Label {
                                    id: networkName
                                    text: networkItem.modelData && networkItem.modelData["interface_name"] ? networkItem.modelData["interface_name"] : ""
                                    font.pointSize: Kirigami.Theme.smallFont.pointSize
                                }
                            }   
                        }
                        Column {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.preferredWidth: 1
                            Layout.horizontalStretchFactor: 30
                            PlasmaComponents.Label {
                                id: receivedSentBytes
                                text: (networkItem.modelData && root.getNetworkBytes(networkItem.modelData)) || ""
                                font.pointSize: Kirigami.Theme.smallFont.pointSize
                            }
                        }
                        Column {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.preferredWidth: 1
                            Layout.horizontalStretchFactor: 30
                            PlasmaComponents.Label {
                                text: (networkItem.modelData && root.getNetworkBytesTotal(networkItem.modelData)) || ""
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
