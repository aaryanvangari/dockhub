pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.plasma.components 3.0 as PlasmaComponents
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import "../IconNames.js" as IconNames
import "../shared" as Shared
import "." as Components

ColumnLayout {
    id: root

    property var server
    property var glancesData
    property bool showImages: false
    property bool showVolumes: false
    property bool showMoreDetails: false
    property bool showProcessList: false
    property bool showNetworkList: false
    property bool showDiskIOList: false
    property var clipboard

    signal moreClicked()

    Layout.fillWidth: true
    spacing: Kirigami.Units.smallSpacing

    function uptime(seconds) {
        seconds = Math.max(0, Math.floor(seconds));
    
        const weeks = Math.floor(seconds / 604800);
        const days = Math.floor((seconds % 604800) / 86400);
        const hours = Math.floor((seconds % 86400) / 3600);
        const minutes = Math.floor((seconds % 3600) / 60);
        const secs = seconds % 60;
    
        if (weeks > 0)
            return `${weeks}w - ${days}d ${hours}h`;
    
        if (days > 0)
            return `${days}d - ${hours}h:${minutes}m`;
    
        if (hours > 0)
            return `${hours}h:${minutes}m:${secs}s`;
    
        if (minutes > 0)
            return `${minutes}m:${secs}s`;
    
        return `${secs}s`;
    }

    function getUptimeText(uptime) {
        if (uptime && uptime.seconds !== undefined) {
            return uptime.seconds === null ? Shared.Strings.metricUnavailable : root.uptime(root.glancesData.uptime.seconds)
        }
    }

    function utilizationColor(value) {
        if (!isFinite(value))
            return Kirigami.Theme.textColor;
        if (value < 50)
            return Plasmoid.configuration.glancesResourceUtilizationColorLessThan50;
        if (value < 75)
            return Plasmoid.configuration.glancesResourceUtilizationColorLessThan75;
        if (value < 90)
            return Plasmoid.configuration.glancesResourceUtilizationColorLessThan90;
        return Plasmoid.configuration.glancesResourceUtilizationColorGreaterThan90;
    }
    function memoryText(memory) {
        let memoryUsage = ""
        if (memory !== null && memory !== undefined) {
            memoryUsage = memory.used !== null && memory.total !== null
                    ? root.memoryBytesToGb(memory.used) + "/" + root.memoryBytesToGb(memory.total) + " " + Shared.Strings.gibibyteUnit
                    : ""
        }
        
        return memoryUsage
    }
    function swapText(swap) {
        let swapUsage = ""
        if (swap !== null && swap !== undefined) {
            swapUsage = swap.used !== null && swap.total !== undefined
                    ? root.memoryBytesToGb(swap.used) + "/" + root.memoryBytesToGb(swap.total) + " " + Shared.Strings.gibibyteUnit
                    : ""
        }
        
        return swapUsage
    }
    function memoryBytesToGb(bytes) {
        return bytes !== null && bytes !== undefined && isFinite(Number(bytes))
                ? (Number(bytes) / (1024 * 1024 * 1024)).toFixed(1) : "";
    }
    function cpuHzToGhz(hz) {
        return hz !== null && hz !== undefined && isFinite(Number(hz))
                ? (Number(hz) / (1024 * 1024 * 1024)).toFixed(1) : "";
    }
    function cpuText(quicklook) {
        if (quicklook !== null && quicklook !== undefined) {
            const ghzs = root.cpuHzToGhz(quicklook.cpu_hz_current) + "/" + root.cpuHzToGhz(quicklook.cpu_hz) + " " + Shared.Strings.gibihzUnit;
            return ghzs;
        }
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
        if (ratio < 0.5)
            return Plasmoid.configuration.glancesLoadColorLessThan_5;
        if (ratio < 0.75)
            return Plasmoid.configuration.glancesLoadColorLessThan_75;
        if (ratio < 1)
            return Plasmoid.configuration.glancesLoadColorLessThan1;
        return Plasmoid.configuration.glancesLoadColorGreaterThan1;
    }
    function getSensorLabel(sensor) {
        if (sensor) {
            let sensorLabel = ""
            const meanFound = /mean/i.test(sensor.label)
            if (meanFound) sensorLabel = sensor.label.replace(" (mean)", "")
            else sensorLabel = sensor.label
            return sensorLabel
        }
    }
    
    ColumnLayout {
        RowLayout {
            visible: root.server.online
            Layout.fillWidth: true
            FlexboxLayout {
                visible: root.server.glancesEnabled
                RowLayout {
                    Rectangle {
                        Layout.preferredWidth: 7
                        Layout.preferredHeight: 7
                        radius: width / 2
                        color: root.glancesData.status === "connected" ? Kirigami.Theme.positiveTextColor : Kirigami.Theme.negativeTextColor
                    }
                    PlasmaComponents.Label {
                        text: Shared.Strings.glances
                        font.pointSize: Kirigami.Theme.smallFont.pointSize
                    }    
                }
                Item { Layout.fillWidth: true }  // spacer
                RowLayout {
                    PlasmaComponents.Label {
                        text: Shared.Strings.refreshesIn
                        font.pointSize: Kirigami.Theme.smallFont.pointSize
                    }
                    Components.TimerMetric {
                        size: 18
                        refreshInterval: Plasmoid.configuration.glancesUpdateInterval || 10
                        lastUpdatedTimestamp: root.glancesData.lastUpdated || 0
                    }
                }
            }
        }
        ColumnLayout {
            id: glancesContainer
            RowLayout {
                RowLayout {
                    Layout.horizontalStretchFactor: 60
                    Components.CircularMetric {
                        visible: root.server.glancesEnabled
                        Layout.preferredWidth: 90
                        title: Shared.Strings.cpuLabel
                        value: Number.isFinite(root.glancesData.cpu.percent) ? root.glancesData.cpu.percent : NaN
                        indicatorColor: root.utilizationColor(value)
                        loading: root.glancesData.status === "connecting"
                        subtitle: root.glancesData && root.glancesData.quicklook ? root.cpuText(root.glancesData && root.glancesData.quicklook) : ""
                    }
                    Components.CircularMetric {
                        visible: root.server.glancesEnabled
                        Layout.preferredWidth: 90
                        title: Shared.Strings.memory
                        value: Number.isFinite(root.glancesData.memory.percent) ? root.glancesData.memory.percent : NaN
                        indicatorColor: root.utilizationColor(value)
                        loading: root.glancesData.status === "connecting"
                        subtitle: root.glancesData && root.glancesData.memory ? root.memoryText(root.glancesData.memory) : ""
                    }
                    Components.CircularMetric {
                        visible: root.server.glancesEnabled
                        Layout.preferredWidth: 90
                        title: Shared.Strings.swap
                        value: root.glancesData.swap && root.glancesData.swap.percent ? Number.isFinite(root.glancesData.swap.percent) ? root.glancesData.swap.percent : NaN : NaN
                        indicatorColor: root.utilizationColor(value)
                        loading: root.glancesData.status === "connecting"
                        subtitle: root.glancesData && root.glancesData.swap ? root.swapText(root.glancesData.swap) : ""
                    }
                    Components.CircularMetric {
                        visible: root.server.glancesEnabled
                        Layout.preferredWidth: 90
                        title: Shared.Strings.gpu
                        value: root.glancesData.gpu && root.glancesData.gpu.proc_percent !== null ? root.glancesData.gpu.proc_percent : NaN
                        indicatorColor: root.utilizationColor(value)
                        loading: root.glancesData.status === "connecting"
                        subtitle: root.glancesData.gpu && root.glancesData.gpu.mem_percent !== null ? "VRAM: " + root.glancesData.gpu.mem_percent + "%" : "0%"
                    }
                }
                Item { Layout.fillWidth: true }
                ColumnLayout {
                    id: loadAverage
                    Layout.horizontalStretchFactor: 40
                    spacing: Kirigami.Units.smallSpacing
                    RowLayout {
                        id: cpu_cores
                        spacing: Kirigami.Units.smallSpacing
                        PlasmaComponents.Label {
                            Layout.alignment: Qt.AlignHCenter
                            text: Shared.Strings.cores
                            font.pointSize: Kirigami.Theme.smallFont.pointSize
                        }
                        PlasmaComponents.Label {
                            Layout.alignment: Qt.AlignRight
                            font.bold: true
                            text: root.glancesData && root.glancesData.quicklook ? root.glancesData.quicklook.cpu_log_core + " Lg" + " / " + root.glancesData.quicklook.cpu_phys_core + " Phy" : ""
                            font.pointSize: Kirigami.Theme.smallFont.pointSize
                        }
                    }
                    RowLayout {
                        PlasmaComponents.Label {
                            Layout.alignment: Qt.AlignHCenter
                            text: Shared.Strings.loadAverage
                            font.pointSize: Kirigami.Theme.smallFont.pointSize
                        }
                        RowLayout {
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
                            }
                        }
                    }
                    RowLayout {
                        RowLayout {
                            id: uptime
                            spacing: Kirigami.Units.smallSpacing
                            PlasmaComponents.Label {
                                Layout.alignment: Qt.AlignHCenter
                                text: Shared.Strings.uptime
                                font.pointSize: Kirigami.Theme.smallFont.pointSize
                            }
                            RowLayout {
                                spacing: 4
                                ColumnLayout {
                                    spacing: 2
                                    PlasmaComponents.Label {
                                        Layout.alignment: Qt.AlignHCenter
                                        text: root.glancesData && root.glancesData.uptime ? root.getUptimeText(root.glancesData.uptime) : ""
                                        font.bold: true
                                        font.pointSize: Kirigami.Theme.smallFont.pointSize
                                    }
                                }
                            }
                        }
                    }
                }
            }
            RowLayout {
                Repeater {
                    id: sensorsList
                    model: root.glancesData.sensors
                    delegate: RowLayout {
                        spacing: 2
                        id: sensorItem
                        required property var modelData
                        PlasmaComponents.Label {
                            text: root.getSensorLabel(sensorItem.modelData)
                            font.pointSize: Kirigami.Theme.smallFont.pointSize
                        }
                        Components.TemperatureMetric {
                            size: 40
                            unit: sensorItem.modelData && sensorItem.modelData.unit === "C" ? "℃" : "℉"
                            title: root.getSensorLabel(sensorItem.modelData)
                            value: Number.isFinite(sensorItem.modelData.value) ? sensorItem.modelData.value : NaN
                            indicatorColor: root.utilizationColor(value)
                            loading: root.glancesData.status === "connecting"
                        }
                    }
                }
                GridLayout {
                    rows: 2
                    columns: 2
                    columnSpacing: 2
                    PlasmaComponents.Button {
                        text: Shared.Strings.showProcessList
                        Layout.preferredHeight: 20
                        font.pointSize: Kirigami.Theme.smallFont.pointSize
                        display: QQC2.AbstractButton.TextOnly
                        Accessible.name: Shared.Strings.showProcessList
                        PlasmaComponents.ToolTip.text: Shared.Strings.showProcessList
                        PlasmaComponents.ToolTip.visible: hovered
                        onClicked: root.showProcessList = !root.showProcessList
                    }
                    PlasmaComponents.Button {
                        text: Shared.Strings.showNetworkList
                        Layout.preferredHeight: 20
                        font.pointSize: Kirigami.Theme.smallFont.pointSize
                        display: QQC2.AbstractButton.TextOnly
                        Accessible.name: Shared.Strings.showNetworkList
                        PlasmaComponents.ToolTip.text: Shared.Strings.showNetworkList
                        PlasmaComponents.ToolTip.visible: hovered
                        onClicked: root.showNetworkList = !root.showNetworkList
                    }
                    PlasmaComponents.Button {
                        text: Shared.Strings.showDiskIOList
                        Layout.preferredHeight: 20
                        font.pointSize: Kirigami.Theme.smallFont.pointSize
                        display: QQC2.AbstractButton.TextOnly
                        Accessible.name: Shared.Strings.showDiskIOList
                        PlasmaComponents.ToolTip.text: Shared.Strings.showDiskIOList
                        PlasmaComponents.ToolTip.visible: hovered
                        onClicked: root.showDiskIOList = !root.showDiskIOList
                    }   
                }
            }

            Components.ProcessList {
                visible: root.showProcessList
                glancesData: root.glancesData
                sortBy: "memory"
                limit: 20
                sortDirection: "descending"
                clipboard: root.clipboard
            }

            Components.NetworkList {
                visible: root.showNetworkList
                glancesData: root.glancesData
                sortBy: "bytes_recv_cumul"
                limit: 20
                sortDirection: "desc"
                clipboard: root.clipboard
            }

            Components.DiskIOList {
                visible: root.showDiskIOList
                glancesData: root.glancesData
                sortBy: "read_bytes_cumul"
                limit: 20
                sortDirection: "desc"
                clipboard: root.clipboard
            }
        }
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 1
        color: Qt.alpha(Kirigami.Theme.textColor, 0.25)
    }

    ColumnLayout {
        RowLayout {
            visible: root.server.online
            Layout.fillWidth: true
            RowLayout {
                spacing: 4
                RowLayout {
                    Rectangle {
                        Layout.preferredWidth: 7
                        Layout.preferredHeight: 7
                        radius: width / 2
                        color: root.server.online ? Kirigami.Theme.positiveTextColor : Kirigami.Theme.negativeTextColor
                    }
                    PlasmaComponents.Label {
                        text: Shared.Strings.docker
                        font.bold: true
                        font.pointSize: Kirigami.Theme.smallFont.pointSize
                    }   
                }
                Item { Layout.fillWidth: true }  // spacer
                RowLayout {
                    PlasmaComponents.Label {
                        text: Shared.Strings.refreshesIn
                        font.pointSize: Kirigami.Theme.smallFont.pointSize
                    }
                    Components.TimerMetric {
                        size: 18
                        refreshInterval: Plasmoid.configuration.serverOverviewRefreshInterval || 45
                        lastUpdatedTimestamp: root.server.lastUpdated || 0
                    }   
                }
            }
        }
        RowLayout {
            visible: root.server.online
            Layout.fillWidth: true
            Layout.minimumWidth: 100
            spacing: 2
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
            PlasmaComponents.Button {
                text: Shared.Strings.more
                Layout.preferredHeight: 20
                font.pointSize: Kirigami.Theme.smallFont.pointSize
                display: QQC2.AbstractButton.TextOnly
                Accessible.name: Shared.Strings.more
                PlasmaComponents.ToolTip.text: Shared.Strings.more
                PlasmaComponents.ToolTip.visible: hovered
                onClicked: root.showMoreDetails = !root.showMoreDetails
            }
        }
    }

    Loader {
        Layout.fillWidth: true

        active: root.showMoreDetails
        visible: active

        sourceComponent: Component {
            GridLayout {
                Layout.fillWidth: true

                columns: 2
                columnSpacing: 12
                rowSpacing: 4

                Components.ServerMetric {
                    iconName: IconNames.operatingSystem
                    metricText: Shared.Strings.valueLabel(
                        Shared.Strings.operatingSystem,
                        root.server.operatingSystem
                    )
                }

                Components.ServerMetric {
                    iconName: IconNames.kernelVersion
                    metricText: Shared.Strings.valueLabel(
                        Shared.Strings.kernelVersion,
                        root.server.kernelVersion
                    )
                }

                Components.ServerMetric {
                    iconName: IconNames.driver
                    metricText: Shared.Strings.valueLabel(
                        Shared.Strings.driver,
                        root.server.driver
                    )
                }

                Components.ServerMetric {
                    iconName: IconNames.logDriver
                    metricText: Shared.Strings.valueLabel(
                        Shared.Strings.logDriver,
                        root.server.logDriver
                    )
                }

                Components.ServerMetric {
                    iconName: IconNames.dockerRootDir
                    metricText: Shared.Strings.valueLabel(
                        Shared.Strings.dockerRootDir,
                        root.server.dockerRootDir
                    )
                    tooltipEnabled: true
                }

                Components.ServerMetric {
                    iconName: IconNames.serverVersion
                    metricText: Shared.Strings.valueLabel(
                        Shared.Strings.serverVersion,
                        root.server.serverVersion
                    )
                }

                Components.ServerMetric {
                    iconName: IconNames.apiVersion
                    metricText: Shared.Strings.valueLabel(
                        Shared.Strings.apiVersion,
                        root.server.apiVersion
                    )
                }

                Components.ServerMetric {
                    iconName: IconNames.minApiVersion
                    metricText: Shared.Strings.valueLabel(
                        Shared.Strings.minApiVersion,
                        root.server.minApiVersion
                    )
                }
            }
        }
    }
}
