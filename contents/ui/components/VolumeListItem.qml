import QtQuick
import "../shared" as Shared
import "../IconNames.js" as IconNames
import QtQuick.Layouts
import org.kde.plasma.components 3.0 as PlasmaComponents
import org.kde.kirigami as Kirigami

Item {
    id: volumeRow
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
                source: IconNames.volume
                Layout.preferredWidth: 20
                Layout.preferredHeight: 20
            }
            PlasmaComponents.Label {
                Layout.fillWidth: true
                text: volumeRow.modelData.Name || volumeRow.modelData.name || "—"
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
            PlasmaComponents.Label {
                Layout.fillWidth: true
                text: Shared.Strings.valueLabel(Shared.Strings.driver, volumeRow.modelData.Driver || "—")
                opacity: 0.8
                font.pixelSize: 12
                elide: Text.ElideRight
            }
            UsageTag {
                used: controller.volumeIsUsed(volumeRow.modelData)
                Layout.rightMargin: 14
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
        onClicked: volumeRow.clicked()
    }
}
