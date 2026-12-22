import QtQuick
import "../shared" as Shared
import "../IconNames.js" as IconNames
import "ContainerData.js" as ContainerData
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.plasma.components 3.0 as PlasmaComponents
import org.kde.kirigami as Kirigami

QQC2.Frame {
    id: delegateRoot
    property var clipboard
    property var shellLauncher
    required property var modelData
    property var controller
    signal clicked()

    readonly property int containerNameFontSizeOffset: 0
    readonly property int imageNameFontSizeOffset: 3
    readonly property int detailFontSizeOffset: 2
    readonly property int minimumDetailFontSize: 6
    readonly property int actionIconSize: Kirigami.Units.iconSizes.small
    readonly property int metricsGap: 16
    readonly property int actionCellSize: Kirigami.Units.gridUnit * 1.35
    readonly property int actionColumnWidth: actionCellSize * 6
    readonly property int actionColumnSpacing: 10
    readonly property int rowSpacing: 5
    readonly property bool running: ContainerData.isRunning(modelData)
    readonly property bool paused: String(modelData.State || "").toLowerCase() === "paused"
    readonly property bool darkTheme: Kirigami.Theme.backgroundColor.hsvValue < 0.5
    readonly property bool shellSupported: {
        const server = controller.selectedServer;
        return server && (server.connectionType === "socket" || server.connectionType === "ssh" ||
                          (server.connectionType === "http" && String(server.url || "").toLowerCase().startsWith("http://")));
    }
    readonly property string statusText: ContainerData.statusText(modelData, {
        running: Shared.Strings.running,
        paused: Shared.Strings.paused,
        restarting: Shared.Strings.restarting,
        failed: Shared.Strings.failed,
        stopped: Shared.Strings.stopped
    })
    readonly property color statusColor: ContainerData.statusColor(modelData, controller.configuration, darkTheme) || Kirigami.Theme.textColor
    readonly property int detailFontSize: Math.max(minimumDetailFontSize, Kirigami.Theme.defaultFont.pointSize - detailFontSizeOffset)
    readonly property int detailFontPixelSize: Math.round(Kirigami.Theme.defaultFont.pixelSize * detailFontSize / Kirigami.Theme.defaultFont.pointSize)
    readonly property int imageFontSize: Math.max(minimumDetailFontSize, Kirigami.Theme.defaultFont.pointSize - imageNameFontSizeOffset)
    readonly property string containerIPText: ContainerData.containerIPs(modelData)
    readonly property var containerIPList: containerIPText ? containerIPText.split(", ") : []
    readonly property string containerIPDisplay: containerIPList.length > 1
        ? containerIPList[0] + " +" + (containerIPList.length - 1) : containerIPText
    readonly property string networkNameText: ContainerData.networkNames(modelData).join(", ")
    readonly property var networkNameList: ContainerData.networkNames(modelData)
    readonly property string networkNameDisplay: networkNameList.length > 1
        ? networkNameList[0] + " +" + (networkNameList.length - 1) : networkNameText
    readonly property var portMappings: ContainerData.summaryPortMappings(modelData)
    readonly property var mountMappings: ContainerData.summaryMounts(modelData)

    width: ListView.view ? ListView.view.width : parent.width
    topPadding: 8
    bottomPadding: 8
    leftPadding: 4
    rightPadding: 4
    background: Rectangle {
        color: Kirigami.Theme.backgroundColor
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 1
            color: Qt.alpha(Kirigami.Theme.textColor, 0.25)
        }
    }

    Item {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        implicitHeight: content.implicitHeight

        MouseArea {
            anchors.fill: parent
            onClicked: delegateRoot.clicked()
            cursorShape: Qt.PointingHandCursor
        }

        Item {
            id: content
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            implicitHeight: firstRow.height + metadataRow.height + secondRow.height

            Item {
                id: firstRow
                anchors.left: parent.left
                anchors.right: actions.left
                anchors.rightMargin: delegateRoot.actionColumnSpacing
                anchors.top: parent.top
                height: Math.max(nameLabel.implicitHeight, actionGrid.implicitHeight)

                PlasmaComponents.Label {
                    id: nameLabel
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.rightMargin: delegateRoot.metricsGap
                    anchors.verticalCenter: parent.verticalCenter
                    text: ContainerData.containerName(modelData)
                    font.bold: true
                    color: delegateRoot.statusColor
                    font.pointSize: Kirigami.Theme.defaultFont.pointSize + delegateRoot.containerNameFontSizeOffset
                    elide: Text.ElideRight
                    MouseArea {
                        anchors.fill: parent
                        onClicked: delegateRoot.clicked()
                    }
                }
            }

            Item {
                id: metadataRow
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: firstRow.bottom
                anchors.topMargin: visible ? delegateRoot.rowSpacing : 0
                visible: controller.configuration.showDetailedMetadataRow
                height: visible ? metadataFlow.implicitHeight : 0

                Flow {
                    id: metadataFlow
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    spacing: 8

                    PlasmaComponents.Label {
                        id: idLabel
                        text: ContainerData.shortId(modelData)
                        font.pixelSize: delegateRoot.detailFontPixelSize
                        font.underline: idHover.hovered
        
                        HoverHandler {
                            id: idHover
                            cursorShape: Qt.PointingHandCursor
                        }
        
                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.LeftButton
                            cursorShape: Qt.PointingHandCursor
                            onClicked: clipboard.content = ContainerData.shortId(modelData)
                        }
                        
                        Accessible.role: Accessible.Link
                        Accessible.name: Shared.Strings.copyShortId
                        QQC2.ToolTip.text: Shared.Strings.copyShortId
                        QQC2.ToolTip.visible: idHover.hovered
                        QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    }
                    PlasmaComponents.Label {
                        id: mountsLabel
                        text: Shared.Strings.mounts + ": " + delegateRoot.mountMappings.length
                        font.pixelSize: delegateRoot.detailFontPixelSize
                        font.underline: mountsHover.hovered
                        visible: delegateRoot.mountMappings.length > 0
        
                        HoverHandler {
                            id: mountsHover
                            cursorShape: Qt.PointingHandCursor
                        }
        
                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.LeftButton
                            cursorShape: Qt.PointingHandCursor
                            onClicked: clipboard.content = delegateRoot.mountMappings.map(function (mount) { return mount.copy; }).join("\n")
                        }
                        
                        Accessible.role: Accessible.Link
                        Accessible.name: Shared.Strings.copyVolumeMappings
                        QQC2.ToolTip.text: Shared.Strings.copyVolumeMappings
                        QQC2.ToolTip.visible: mountsHover.hovered
                        QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    }
                    PlasmaComponents.Label {
                        id: ipLabel
                        text: delegateRoot.containerIPDisplay
                        font.pixelSize: delegateRoot.detailFontPixelSize
                        font.underline: ipHover.hovered
                        visible: delegateRoot.containerIPText !== ""
        
                        HoverHandler {
                            id: ipHover
                            cursorShape: Qt.PointingHandCursor
                        }
        
                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.LeftButton
                            cursorShape: Qt.PointingHandCursor
                            onClicked: clipboard.content = delegateRoot.containerIPText
                        }
                        
                        Accessible.role: Accessible.Link
                        Accessible.name: delegateRoot.containerIPText
                        QQC2.ToolTip.text: delegateRoot.containerIPText
                        QQC2.ToolTip.visible: ipHover.hovered
                        QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    }
                    PlasmaComponents.Label {
                        id: networkLabel
                        text: delegateRoot.networkNameDisplay
                        font.pixelSize: delegateRoot.detailFontPixelSize
                        font.underline: networkHover.hovered
                        visible: delegateRoot.networkNameText !== ""
        
                        HoverHandler {
                            id: networkHover
                            cursorShape: Qt.PointingHandCursor
                        }
        
                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.LeftButton
                            cursorShape: Qt.PointingHandCursor
                            onClicked: clipboard.content = delegateRoot.networkNameText
                        }
                        
                        Accessible.role: Accessible.Link
                        Accessible.name: delegateRoot.networkNameText
                        QQC2.ToolTip.text: delegateRoot.networkNameText
                        QQC2.ToolTip.visible: networkHover.hovered
                        QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    }
                    Row {
                        spacing: 2
                        Repeater {
                            model: delegateRoot.portMappings.slice(0, 3)
                            Item {
                                required property var modelData
                                implicitWidth: portTag.implicitWidth
                                implicitHeight: portTag.implicitHeight
                                Tag {
                                    id: portTag
                                    anchors.centerIn: parent
                                    text: modelData.label
                                    foregroundColor: Qt.alpha(Kirigami.Theme.textColor, 0.7)
                                    backgroundColor: delegateRoot.darkTheme ? Qt.alpha(Kirigami.Theme.textColor, 0.1) : Kirigami.Theme.alternateBackgroundColor
                                    fontPixelSize: delegateRoot.detailFontPixelSize
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: clipboard.content = modelData.copy
                                    QQC2.ToolTip.text: modelData.copy
                                    QQC2.ToolTip.visible: containsMouse
                                }
                            }
                        }
                    }
                }
            }

            Item {
                id: secondRow
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: metadataRow.bottom
                height: Math.max(imageLabel.implicitHeight + delegateRoot.rowSpacing,
                                 resourceMetrics.implicitHeight)

                PlasmaComponents.Label {
                    id: imageLabel
                    anchors.left: parent.left
                    anchors.right: resourceMetrics.left
                    anchors.rightMargin: delegateRoot.metricsGap
                    anchors.verticalCenter: parent.verticalCenter
                    text: ContainerData.imageName(modelData)
                    font.pointSize: delegateRoot.imageFontSize
                    elide: Text.ElideRight
                    MouseArea {
                        anchors.fill: parent
                        onClicked: delegateRoot.clicked()
                    }
                }
                Row {
                    id: resourceMetrics
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4
                    PlasmaComponents.Label {
                        visible: delegateRoot.running
                        text: ContainerData.cpu(modelData)
                        font.pointSize: delegateRoot.detailFontSize
                    }
                    PlasmaComponents.Label {
                        visible: delegateRoot.running
                        text: "-"
                        font.pointSize: delegateRoot.detailFontSize
                    }
                    PlasmaComponents.Label {
                        visible: delegateRoot.running
                        text: ContainerData.memoryText(modelData)
                        font.pointSize: delegateRoot.detailFontSize
                    }
                    PlasmaComponents.Label {
                        text: delegateRoot.statusText
                        color: delegateRoot.statusColor
                        leftPadding: 4
                        font.pointSize: delegateRoot.detailFontSize
                        font.bold: true
                    }
                    PlasmaComponents.Label {
                        text: "-"
                        visible: ContainerData.uptime(modelData) !== ""
                        font.pointSize: delegateRoot.detailFontSize
                    }
                    PlasmaComponents.Label {
                        visible: ContainerData.uptime(modelData) !== ""
                        text: ContainerData.uptime(modelData)
                        font.pointSize: delegateRoot.detailFontSize
                    }
                }
            }

            Item {
                id: actions
                anchors.right: parent.right
                anchors.top: parent.top
                width: delegateRoot.actionColumnWidth
                height: content.implicitHeight

                GridLayout {
                    id: actionGrid
                    anchors.right: parent.right
                    anchors.top: parent.top
                    width: implicitWidth
                    columns: delegateRoot.running ? 6 : delegateRoot.paused ? 4 : 2
                    columnSpacing: 0
                    rowSpacing: 0

                    PlasmaComponents.ToolButton {
                        visible: delegateRoot.running && delegateRoot.shellSupported
                        Layout.preferredWidth: delegateRoot.actionCellSize
                        Layout.preferredHeight: delegateRoot.actionCellSize
                        Layout.minimumWidth: delegateRoot.actionCellSize
                        Layout.maximumWidth: delegateRoot.actionCellSize
                        icon.name: IconNames.shell
                        icon.width: delegateRoot.actionIconSize
                        icon.height: delegateRoot.actionIconSize
                        display: QQC2.AbstractButton.IconOnly
                        QQC2.ToolTip.text: Shared.Strings.shell
                        QQC2.ToolTip.visible: hovered
                        onClicked: shellLauncher.open(String(modelData.Id || ""), controller.selectedServer, controller.configuration.terminalProgram || "konsole")
                    }
                    PlasmaComponents.ToolButton {
                        visible: delegateRoot.running
                        Layout.preferredWidth: delegateRoot.actionCellSize
                        Layout.preferredHeight: delegateRoot.actionCellSize
                        Layout.minimumWidth: delegateRoot.actionCellSize
                        Layout.maximumWidth: delegateRoot.actionCellSize
                        icon.name: IconNames.logs
                        icon.width: delegateRoot.actionIconSize
                        icon.height: delegateRoot.actionIconSize
                        display: QQC2.AbstractButton.IconOnly
                        QQC2.ToolTip.text: Shared.Strings.logs
                        QQC2.ToolTip.visible: hovered
                        onClicked: controller.openResource("Logs", false, {
                            id: modelData.Id,
                            name: ContainerData.containerName(modelData)
                        })
                    }
                    PlasmaComponents.ToolButton {
                        visible: delegateRoot.running || delegateRoot.paused
                        Layout.preferredWidth: delegateRoot.actionCellSize
                        Layout.preferredHeight: delegateRoot.actionCellSize
                        Layout.minimumWidth: delegateRoot.actionCellSize
                        Layout.maximumWidth: delegateRoot.actionCellSize
                        icon.name: IconNames.containerStop
                        icon.width: delegateRoot.actionIconSize
                        icon.height: delegateRoot.actionIconSize
                        display: QQC2.AbstractButton.IconOnly
                        QQC2.ToolTip.text: Shared.Strings.stopContainer
                        QQC2.ToolTip.visible: hovered
                        onClicked: controller.setContainerState(modelData, false)
                    }
                    PlasmaComponents.ToolButton {
                        visible: delegateRoot.running || delegateRoot.paused
                        Layout.preferredWidth: delegateRoot.actionCellSize
                        Layout.preferredHeight: delegateRoot.actionCellSize
                        Layout.minimumWidth: delegateRoot.actionCellSize
                        Layout.maximumWidth: delegateRoot.actionCellSize
                        icon.name: IconNames.containerRestart
                        icon.width: delegateRoot.actionIconSize
                        icon.height: delegateRoot.actionIconSize
                        display: QQC2.AbstractButton.IconOnly
                        QQC2.ToolTip.text: Shared.Strings.restart
                        QQC2.ToolTip.visible: hovered
                        onClicked: controller.restartContainer(modelData)
                    }
                    PlasmaComponents.ToolButton {
                        visible: delegateRoot.running
                        Layout.preferredWidth: delegateRoot.actionCellSize
                        Layout.preferredHeight: delegateRoot.actionCellSize
                        Layout.minimumWidth: delegateRoot.actionCellSize
                        Layout.maximumWidth: delegateRoot.actionCellSize
                        icon.name: IconNames.paused
                        icon.width: delegateRoot.actionIconSize
                        icon.height: delegateRoot.actionIconSize
                        display: QQC2.AbstractButton.IconOnly
                        QQC2.ToolTip.text: Shared.Strings.pauseContainer
                        QQC2.ToolTip.visible: hovered
                        onClicked: controller.pauseContainer(modelData)
                    }
                    PlasmaComponents.ToolButton {
                        visible: delegateRoot.paused
                        Layout.preferredWidth: delegateRoot.actionCellSize
                        Layout.preferredHeight: delegateRoot.actionCellSize
                        Layout.minimumWidth: delegateRoot.actionCellSize
                        Layout.maximumWidth: delegateRoot.actionCellSize
                        icon.name: IconNames.containerStart
                        icon.width: delegateRoot.actionIconSize
                        icon.height: delegateRoot.actionIconSize
                        display: QQC2.AbstractButton.IconOnly
                        QQC2.ToolTip.text: Shared.Strings.resumeContainer
                        QQC2.ToolTip.visible: hovered
                        onClicked: controller.setContainerState(modelData, true, true)
                    }
                    PlasmaComponents.ToolButton {
                        visible: !delegateRoot.running && !delegateRoot.paused
                        Layout.preferredWidth: delegateRoot.actionCellSize
                        Layout.preferredHeight: delegateRoot.actionCellSize
                        Layout.minimumWidth: delegateRoot.actionCellSize
                        Layout.maximumWidth: delegateRoot.actionCellSize
                        icon.name: IconNames.containerStart
                        icon.width: delegateRoot.actionIconSize
                        icon.height: delegateRoot.actionIconSize
                        display: QQC2.AbstractButton.IconOnly
                        QQC2.ToolTip.text: Shared.Strings.startContainer
                        QQC2.ToolTip.visible: hovered
                        onClicked: controller.setContainerState(modelData, true)
                    }
                    PlasmaComponents.ToolButton {
                        visible: true
                        Layout.preferredWidth: delegateRoot.actionCellSize
                        Layout.preferredHeight: delegateRoot.actionCellSize
                        Layout.minimumWidth: delegateRoot.actionCellSize
                        Layout.maximumWidth: delegateRoot.actionCellSize
                        icon.name: IconNames.remove
                        icon.width: delegateRoot.actionIconSize
                        icon.height: delegateRoot.actionIconSize
                        display: QQC2.AbstractButton.IconOnly
                        QQC2.ToolTip.text: Shared.Strings.actionDelete
                        QQC2.ToolTip.visible: hovered
                        onClicked: controller.removeContainer(modelData)
                    }
                }
            }
        }
    }
}
