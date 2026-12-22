pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.plasma.components 3.0 as PlasmaComponents
import org.kde.kirigami as Kirigami
import "../shared" as Shared
import "." as Components

ColumnLayout {
    id: root

    property var server
    property var glancesData
    property bool showImages: false
    property bool showVolumes: false

    signal moreClicked()

    Layout.fillWidth: true
    spacing: Kirigami.Units.smallSpacing

    function utilizationColor(value) {
        if (!isFinite(value)) return Kirigami.Theme.textColor;
        if (value < 50) return Kirigami.Theme.positiveTextColor;
        if (value < 75) return "#d6a500";
        if (value < 90) return "#e87500";
        return Kirigami.Theme.negativeTextColor;
    }
    function memoryText(bytes) {
        return bytes !== null && bytes !== undefined && isFinite(Number(bytes))
                ? (Number(bytes) / (1024 * 1024 * 1024)).toFixed(1) + " " + Shared.Strings.gibibyteUnit
                : "";
    }
    function statusText(status) {
        if (status === "connecting") return Shared.Strings.glancesConnecting;
        if (status === "connected") return Shared.Strings.glancesConnected;
        if (status === "disconnected") return Shared.Strings.glancesDisconnected;
        if (status === "error") return Shared.Strings.glancesError;
        return Shared.Strings.disabled;
    }
    function loadColor(value) {
        if (value === null || value === undefined || !isFinite(Number(value))) return Kirigami.Theme.textColor;
        const cores = Number(glancesData.logicalCpuCount || server.cores);
        if (!isFinite(cores) || cores <= 0) return Kirigami.Theme.textColor;
        const ratio = Number(value) / cores;
        if (ratio < 0.5) return Kirigami.Theme.positiveTextColor;
        if (ratio < 0.75) return "#d6a500";
        if (ratio < 1) return "#e87500";
        return Kirigami.Theme.negativeTextColor;
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Kirigami.Units.smallSpacing

        Components.CircularMetric {
            visible: root.server.glancesEnabled
            Layout.preferredWidth: 76
            title: Shared.Strings.cpuLabel
            value: Number.isFinite(root.glancesData.cpu.percent) ? root.glancesData.cpu.percent : NaN
            indicatorColor: root.utilizationColor(value)
            loading: root.glancesData.status === "connecting"
            subtitle: Shared.Strings.valueLabel(
                Shared.Strings.cores,
                root.glancesData.logicalCpuCount || root.server.cores
            )
        }

        Components.CircularMetric {
            visible: root.server.glancesEnabled
            Layout.preferredWidth: 90
            title: Shared.Strings.memory
            value: Number.isFinite(root.glancesData.memory.percent) ? root.glancesData.memory.percent : NaN
            indicatorColor: root.utilizationColor(value)
            loading: root.glancesData.status === "connecting"
            subtitle: root.glancesData.memory.used !== null && root.glancesData.memory.total !== null
                    ? root.memoryText(root.glancesData.memory.used) + " / " + root.memoryText(root.glancesData.memory.total)
                    : ""
        }

        Components.CircularMetric {
            visible: root.server.glancesEnabled
            Layout.preferredWidth: 90
            title: Shared.Strings.gpu
            value: root.glancesData.gpu !== null ? root.glancesData.gpu.proc_percent: NaN
            indicatorColor: root.utilizationColor(value)
            loading: root.glancesData.status === "connecting"
            subtitle: root.glancesData.gpu !== null ? "VRAM: "+(root.glancesData.gpu.mem_percent) + "%" : "0%"
        }

        ColumnLayout {
            visible: root.server.glancesEnabled
            Layout.preferredWidth: 84
            Layout.maximumWidth: 84
            spacing: 2
            PlasmaComponents.Label {
                Layout.alignment: Qt.AlignHCenter
                text: Shared.Strings.loadAverage
                font.bold: true
                font.pointSize: Kirigami.Theme.smallFont.pointSize
            }
            RowLayout {
                Layout.fillWidth: true
                spacing: 4
                ColumnLayout {
                    spacing: 2
                    PlasmaComponents.Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: root.glancesData.load.min1 === null ? Shared.Strings.metricUnavailable : Number(root.glancesData.load.min1).toFixed(1)
                        color: root.loadColor(root.glancesData.load.min1)
                        font.bold: true
                        font.pointSize: Kirigami.Theme.smallFont.pointSize
                    }
                    PlasmaComponents.Label { Layout.alignment: Qt.AlignHCenter; text: Shared.Strings.oneMinute; font.pointSize: Kirigami.Theme.smallFont.pointSize; opacity: 0.75 }
                }
                ColumnLayout {
                    spacing: 2
                    PlasmaComponents.Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: root.glancesData.load.min5 === null ? Shared.Strings.metricUnavailable : Number(root.glancesData.load.min5).toFixed(1)
                        color: root.loadColor(root.glancesData.load.min5)
                        font.bold: true
                        font.pointSize: Kirigami.Theme.smallFont.pointSize
                    }
                    PlasmaComponents.Label { Layout.alignment: Qt.AlignHCenter; text: Shared.Strings.fiveMinutes; font.pointSize: Kirigami.Theme.smallFont.pointSize; opacity: 0.75 }
                }
                ColumnLayout {
                    spacing: 2
                    PlasmaComponents.Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: root.glancesData.load.min15 === null ? Shared.Strings.metricUnavailable : Number(root.glancesData.load.min15).toFixed(1)
                        color: root.loadColor(root.glancesData.load.min15)
                        font.bold: true
                        font.pointSize: Kirigami.Theme.smallFont.pointSize
                    }
                    PlasmaComponents.Label { Layout.alignment: Qt.AlignHCenter; text: Shared.Strings.fifteenMinutes; font.pointSize: Kirigami.Theme.smallFont.pointSize; opacity: 0.75 }
                }
            }
        }

        ColumnLayout {
            visible: root.server.online
            Layout.fillWidth: true
            Layout.minimumWidth: 100
            spacing: 2
            PlasmaComponents.Label {
                text: Shared.Strings.docker
                font.bold: true
                font.pointSize: Kirigami.Theme.smallFont.pointSize
            }
            PlasmaComponents.Label {
                Layout.fillWidth: true
                text: Shared.Strings.valueLabel(Shared.Strings.containersLabel, root.server.running + "/" + root.server.containers)
                elide: Text.ElideRight
                font.pointSize: Kirigami.Theme.smallFont.pointSize
            }
            PlasmaComponents.Label {
                Layout.fillWidth: true
                text: Shared.Strings.valueLabel(Shared.Strings.nodes, root.server.nodes)
                elide: Text.ElideRight
                font.pointSize: Kirigami.Theme.smallFont.pointSize
            }
            PlasmaComponents.Label {
                visible: root.showImages
                Layout.fillWidth: true
                text: Shared.Strings.valueLabel(Shared.Strings.images, root.server.images)
                elide: Text.ElideRight
                font.pointSize: Kirigami.Theme.smallFont.pointSize
            }
            PlasmaComponents.Label {
                visible: root.showVolumes
                Layout.fillWidth: true
                text: Shared.Strings.valueLabel(Shared.Strings.volumes, root.server.volumes)
                elide: Text.ElideRight
                font.pointSize: Kirigami.Theme.smallFont.pointSize
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Kirigami.Units.smallSpacing

        RowLayout {
            visible: root.server.glancesEnabled
            spacing: 4
            Rectangle {
                Layout.preferredWidth: 7
                Layout.preferredHeight: 7
                radius: width / 2
                color: root.glancesData.status === "connected" ? Kirigami.Theme.positiveTextColor : Kirigami.Theme.negativeTextColor
            }
            PlasmaComponents.Label { text: Shared.Strings.glances; font.pointSize: Kirigami.Theme.smallFont.pointSize }
        }
        RowLayout {
            spacing: 4
            Rectangle {
                Layout.preferredWidth: 7
                Layout.preferredHeight: 7
                radius: width / 2
                color: root.server.online ? Kirigami.Theme.positiveTextColor : Kirigami.Theme.negativeTextColor
            }
            PlasmaComponents.Label { text: Shared.Strings.docker; font.pointSize: Kirigami.Theme.smallFont.pointSize }
        }
        Item { Layout.fillWidth: true }
        PlasmaComponents.ToolButton {
            text: "..."
            display: QQC2.AbstractButton.TextOnly
            Accessible.name: Shared.Strings.more
            PlasmaComponents.ToolTip.text: Shared.Strings.more
            PlasmaComponents.ToolTip.visible: hovered
            onClicked: root.moreClicked()
        }
    }
}
