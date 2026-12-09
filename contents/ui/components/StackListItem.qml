import QtQuick
import "../shared" as Shared
import "../IconNames.js" as IconNames
import QtQuick.Layouts
import org.kde.plasma.components 3.0 as PlasmaComponents
import org.kde.kirigami as Kirigami

Item {
    id: stackRow
    required property var modelData
    property var controller
    property var clipboard
    property var shellLauncher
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
                source: IconNames.stack
                Layout.preferredWidth: 20
                Layout.preferredHeight: 20
            }
            ColumnLayout {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                spacing: 2
                PlasmaComponents.Label {
                    Layout.fillWidth: true
                    text: stackRow.modelData.name || "—"
                    font.bold: true
                    elide: Text.ElideRight
                }
                PlasmaComponents.Label {
                    Layout.fillWidth: true
                    text: String(stackRow.modelData.containers) + " " + (stackRow.modelData.containers === 1 ? Shared.Strings.container : Shared.Strings.containersLower) + " · " + String(stackRow.modelData.running) + " " + Shared.Strings.runningLower
                    opacity: 0.8
                    font.pixelSize: 12
                }
            }
            Kirigami.Icon {
                source: IconNames.next
                Layout.preferredWidth: 16
                Layout.preferredHeight: 16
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
        onClicked: stackRow.clicked()
    }
}
