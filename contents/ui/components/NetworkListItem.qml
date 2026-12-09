import QtQuick
import "../shared" as Shared
import "../IconNames.js" as IconNames
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.plasma.components 3.0 as PlasmaComponents
import org.kde.kirigami as Kirigami

Item {
    id: networkRow
    required property var modelData
    property var controller
    property var clipboard
    signal clicked()
    width: ListView.view ? ListView.view.width : parent.width
    implicitHeight: content.implicitHeight + 12

    ColumnLayout {
        id: content
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: 6
        RowLayout {
            Layout.fillWidth: true
            Kirigami.Icon {
                source: IconNames.network
                Layout.preferredWidth: 20
                Layout.preferredHeight: 20
            }
            PlasmaComponents.Label {
                Layout.fillWidth: true
                text: networkRow.modelData.Name || "—"
                font.bold: true
                elide: Text.ElideRight
            }
            Kirigami.Icon {
                source: IconNames.next
                Layout.preferredWidth: 16
                Layout.preferredHeight: 16
            }
        }
        RowLayout {
            Layout.fillWidth: true
            spacing: 8
            RowLayout {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                PlasmaComponents.Label {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    text: Shared.Strings.valueLabel(Shared.Strings.idLabel, String(networkRow.modelData.Id || "").slice(0, 12) || "—")
                    elide: Text.ElideRight
                }
                PlasmaComponents.ToolButton {
                    icon.name: IconNames.copy
                    display: QQC2.AbstractButton.IconOnly
                    QQC2.ToolTip.text: Shared.Strings.copyShortNetworkID
                    QQC2.ToolTip.visible: hovered
                    onClicked: clipboard.content = String(networkRow.modelData.Id || "").slice(0, 12)
                }
            }
            PlasmaComponents.Label {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                text: Shared.Strings.valueLabel(Shared.Strings.driver, networkRow.modelData.Driver || "—")
                elide: Text.ElideRight
            }
            PlasmaComponents.Label {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                text: Shared.Strings.valueLabel(Shared.Strings.scope, networkRow.modelData.Scope || "—")
                elide: Text.ElideRight
            }
        }
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: Qt.alpha(Kirigami.Theme.textColor, 0.25)
        }
    }
    MouseArea {
        anchors.fill: parent
        z: -1
        cursorShape: Qt.PointingHandCursor
        onClicked: networkRow.clicked()
    }
}
