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
    readonly property bool running: ContainerData.isRunning(modelData)
    readonly property bool paused: String(modelData.State || "").toLowerCase() === "paused"
    readonly property bool shellSupported: {
        const server = controller.selectedServer;
        return server && (server.connectionType === "socket" || server.connectionType === "ssh" ||
                          (server.connectionType === "http" && String(server.url || "").toLowerCase().startsWith("http://")));
    }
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
    ColumnLayout {
        anchors.fill: parent
        spacing: 6
        Item {
            Layout.fillWidth: true
            implicitHeight: rowContent.implicitHeight
            MouseArea {
                anchors.fill: parent
                onClicked: delegateRoot.clicked()
                cursorShape: Qt.PointingHandCursor
            }
            ColumnLayout {
                id: rowContent
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                spacing: 3
                RowLayout {
                    Layout.fillWidth: true
                    PlasmaComponents.Label {
                        Layout.fillWidth: true
                        text: ContainerData.containerName(modelData)
                        color: ContainerData.isRunning(modelData) ? Kirigami.Theme.positiveTextColor : Kirigami.Theme.negativeTextColor
                        font.bold: true
                        elide: Text.ElideRight
                    }
                    PlasmaComponents.ToolButton {
                        visible: ContainerData.isRunning(modelData) && delegateRoot.shellSupported
                        display: QQC2.AbstractButton.TextBesideIcon
                        icon.name: IconNames.shell
                        QQC2.ToolTip.text: Shared.Strings.shell
                        QQC2.ToolTip.visible: hovered
                        onClicked: shellLauncher.open(String(modelData.Id || ""), controller.selectedServer, controller.configuration.terminalProgram || "konsole")
                    }
                    PlasmaComponents.ToolButton {
                        visible: ContainerData.isRunning(modelData)
                        icon.name: IconNames.logs                    
                        QQC2.ToolTip.text: Shared.Strings.logs
                        QQC2.ToolTip.visible: hovered
                        onClicked: {
                            controller.openResource("Logs", false, {
                                id: modelData.Id,
                                name: ContainerData.containerName(modelData)
                            });
                        }
                    }
                    PlasmaComponents.ToolButton {
                        visible: !delegateRoot.running && !delegateRoot.paused
                        icon.name: IconNames.containerStart
                        display: QQC2.AbstractButton.IconOnly
                        QQC2.ToolTip.text: Shared.Strings.startContainer
                        QQC2.ToolTip.visible: hovered
                        onClicked: controller.setContainerState(modelData, true)
                    }
                    PlasmaComponents.ToolButton {
                        visible: delegateRoot.running
                        icon.name: IconNames.paused
                        display: QQC2.AbstractButton.IconOnly
                        QQC2.ToolTip.text: Shared.Strings.pauseContainer
                        QQC2.ToolTip.visible: hovered
                        onClicked: controller.pauseContainer(modelData)
                    }
                    PlasmaComponents.ToolButton {
                        visible: delegateRoot.paused
                        icon.name: IconNames.containerStart
                        display: QQC2.AbstractButton.IconOnly
                        QQC2.ToolTip.text: Shared.Strings.resumeContainer
                        QQC2.ToolTip.visible: hovered
                        onClicked: controller.setContainerState(modelData, true, true)
                    }
                    PlasmaComponents.ToolButton {
                        visible: delegateRoot.running || delegateRoot.paused
                        icon.name: IconNames.containerStop
                        display: QQC2.AbstractButton.IconOnly
                        QQC2.ToolTip.text: Shared.Strings.stopContainer
                        QQC2.ToolTip.visible: hovered
                        onClicked: controller.setContainerState(modelData, false)
                    }
                    PlasmaComponents.ToolButton {
                        visible: delegateRoot.running || delegateRoot.paused
                        icon.name: IconNames.containerRestart
                        display: QQC2.AbstractButton.IconOnly
                        QQC2.ToolTip.text: Shared.Strings.restart
                        QQC2.ToolTip.visible: hovered
                        onClicked: controller.restartContainer(modelData)
                    }
                    PlasmaComponents.ToolButton {
                        icon.name: IconNames.remove
                        display: QQC2.AbstractButton.IconOnly
                        QQC2.ToolTip.text: Shared.Strings.actionDelete
                        QQC2.ToolTip.visible: hovered
                        onClicked: controller.removeContainer(modelData)
                    }
                }
                Row {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 24
                    spacing: 10
                    Item {
                        width: (parent.width - parent.spacing) / 2
                        height: parent.height
                        RowLayout {
                            anchors.fill: parent
                            spacing: 4
                            Kirigami.Icon {
                                source: IconNames.cpu
                                Layout.preferredWidth: 20
                                Layout.preferredHeight: 20
                            }
                            PlasmaComponents.Label {
                                text: Shared.Strings.cpuLabel
                                opacity: 0.7
                            }
                            PlasmaComponents.Label {
                                text: ContainerData.cpu(modelData)
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                                opacity: 0.9
                            }
                        }
                    }
                    Item {
                        width: (parent.width - parent.spacing) / 2
                        height: parent.height
                        RowLayout {
                            anchors.fill: parent
                            spacing: 4
                            Kirigami.Icon {
                                source: IconNames.memory
                                Layout.preferredWidth: 20
                                Layout.preferredHeight: 20
                            }
                            PlasmaComponents.Label {
                                text: Shared.Strings.memory
                                opacity: 0.7
                            }
                            PlasmaComponents.Label {
                                text: ContainerData.memory(modelData) + " (" + ContainerData.memoryPercent(modelData) + ")"
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                                opacity: 0.9
                            }
                        }
                    }
                }
                Row {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 24
                    spacing: 10
                    Item {
                        width: (parent.width - parent.spacing) / 2
                        height: parent.height
                        RowLayout {
                            anchors.fill: parent
                            spacing: 4
                            Kirigami.Icon {
                                source: IconNames.id
                                Layout.preferredWidth: 20
                                Layout.preferredHeight: 20
                            }
                            PlasmaComponents.Label {
                                text: Shared.Strings.idLabel
                                opacity: 0.7
                            }
                            PlasmaComponents.Label {
                                text: ContainerData.shortId(modelData)
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                                opacity: 0.9
                            }
                            PlasmaComponents.ToolButton {
                                Layout.preferredWidth: 24
                                Layout.preferredHeight: 24
                                icon.name: IconNames.copy
                                display: QQC2.AbstractButton.IconOnly
                                QQC2.ToolTip.text: Shared.Strings.copyShortId
                                QQC2.ToolTip.visible: hovered
                                onClicked: clipboard.content = ContainerData.shortId(modelData)
                            }
                        }
                    }
                    Item {
                        width: (parent.width - parent.spacing) / 2
                        height: parent.height
                        RowLayout {
                            anchors.fill: parent
                            spacing: 4
                            Kirigami.Icon {
                                source: IconNames.containerDetails
                                Layout.preferredWidth: 20
                                Layout.preferredHeight: 20
                            }
                            PlasmaComponents.Label {
                                text: Shared.Strings.status
                                opacity: 0.7
                            }
                            PlasmaComponents.Label {
                                text: ContainerData.field(modelData.Status)
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                                opacity: 0.9
                            }
                        }
                    }
                }
            }
        }
    }
}
