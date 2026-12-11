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
    readonly property int imageNameFontSizeOffset: 1
    readonly property int detailFontSizeOffset: 2
    readonly property int minimumDetailFontSize: 8
    readonly property int runningActionIconSize: Kirigami.Units.iconSizes.small
    readonly property int nonRunningActionIconSize: Kirigami.Units.iconSizes.medium
    readonly property int metricsGap: 16
    readonly property int actionColumnWidth: 72
    readonly property int actionColumnSpacing: 2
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
    readonly property int imageFontSize: Math.max(minimumDetailFontSize, Kirigami.Theme.defaultFont.pointSize - imageNameFontSizeOffset)

    width: ListView.view ? ListView.view.width : parent.width
    padding: 8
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
            implicitHeight: firstRow.height + rowSpacing + secondRow.height
            readonly property int rowSpacing: 0

            Item {
                id: firstRow
                anchors.left: parent.left
                anchors.right: actions.left
                anchors.rightMargin: delegateRoot.actionColumnSpacing
                anchors.top: parent.top
                height: Math.max(nameLabel.implicitHeight, statusMetrics.implicitHeight, topActions.height)

                PlasmaComponents.Label {
                    id: nameLabel
                    anchors.left: parent.left
                    anchors.right: statusMetrics.left
                    anchors.rightMargin: delegateRoot.metricsGap
                    anchors.verticalCenter: parent.verticalCenter
                    text: ContainerData.containerName(modelData)
                    font.bold: true
                    font.pointSize: Kirigami.Theme.defaultFont.pointSize + delegateRoot.containerNameFontSizeOffset
                    elide: Text.ElideRight
                    MouseArea {
                        anchors.fill: parent
                        onClicked: delegateRoot.clicked()
                    }
                }
                Row {
                    id: statusMetrics
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4
                    PlasmaComponents.Label {
                        text: delegateRoot.statusText
                        color: delegateRoot.statusColor
                        font.pointSize: delegateRoot.detailFontSize
                        font.bold: true
                    }
                    PlasmaComponents.Label {
                        text: "-"
                        visible: delegateRoot.running && ContainerData.uptime(modelData) !== ""
                        color: Kirigami.Theme.textColor
                        font.pointSize: delegateRoot.detailFontSize
                    }
                    PlasmaComponents.Label {
                        text: ContainerData.uptime(modelData)
                        visible: delegateRoot.running
                        color: Kirigami.Theme.textColor
                        font.pointSize: delegateRoot.detailFontSize
                    }
                }
            }

            Item {
                id: secondRow
                anchors.left: parent.left
                anchors.right: actions.left
                anchors.rightMargin: delegateRoot.actionColumnSpacing
                anchors.top: firstRow.bottom
                anchors.topMargin: content.rowSpacing
                height: Math.max(imageLabel.implicitHeight,
                                 resourceMetrics.implicitHeight,
                                 delegateRoot.running ? stopAction.implicitHeight : 0)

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
                        visible: !delegateRoot.running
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

                Row {
                    id: topActions
                    anchors.right: parent.right
                    anchors.top: parent.top
                    height: delegateRoot.running ? implicitHeight : 0
                    PlasmaComponents.ToolButton {
                        visible: delegateRoot.running && delegateRoot.shellSupported
                        icon.name: IconNames.shell
                        display: QQC2.AbstractButton.IconOnly
                        QQC2.ToolTip.text: Shared.Strings.shell
                        QQC2.ToolTip.visible: hovered
                        onClicked: shellLauncher.open(String(modelData.Id || ""), controller.selectedServer, controller.configuration.terminalProgram || "konsole")
                    }
                    PlasmaComponents.ToolButton {
                        visible: delegateRoot.running
                        icon.name: IconNames.logs
                        display: QQC2.AbstractButton.IconOnly
                        QQC2.ToolTip.text: Shared.Strings.logs
                        QQC2.ToolTip.visible: hovered
                        onClicked: controller.openResource("Logs", false, {
                            id: modelData.Id,
                            name: ContainerData.containerName(modelData)
                        })
                    }
                }
                PlasmaComponents.ToolButton {
                    id: stopAction
                    anchors.centerIn: delegateRoot.running ? undefined : parent
                    anchors.right: delegateRoot.running ? parent.right : undefined
                    anchors.top: delegateRoot.running ? parent.top : undefined
                    anchors.topMargin: delegateRoot.running ? firstRow.height + content.rowSpacing : 0
                    icon.name: delegateRoot.running ? IconNames.containerStop : IconNames.containerStart
                    icon.width: delegateRoot.running ? delegateRoot.runningActionIconSize : delegateRoot.nonRunningActionIconSize
                    icon.height: delegateRoot.running ? delegateRoot.runningActionIconSize : delegateRoot.nonRunningActionIconSize
                    display: QQC2.AbstractButton.IconOnly
                    QQC2.ToolTip.text: delegateRoot.running ? Shared.Strings.stopContainer
                                         : delegateRoot.paused ? Shared.Strings.resumeContainer
                                         : Shared.Strings.startContainer
                    QQC2.ToolTip.visible: hovered
                    onClicked: controller.setContainerState(modelData, !delegateRoot.running, delegateRoot.paused)
                }
                PlasmaComponents.ToolButton {
                    anchors.right: stopAction.left
                    anchors.top: parent.top
                    anchors.topMargin: firstRow.height + content.rowSpacing
                    visible: delegateRoot.running
                    icon.name: IconNames.paused
                    display: QQC2.AbstractButton.IconOnly
                    QQC2.ToolTip.text: Shared.Strings.pauseContainer
                    QQC2.ToolTip.visible: hovered
                    onClicked: controller.pauseContainer(modelData)
                }
            }
        }
    }
}
