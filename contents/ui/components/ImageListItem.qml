import QtQuick
import "../shared" as Shared
import "../IconNames.js" as IconNames
import "ContainerData.js" as ContainerData
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.plasma.components 3.0 as PlasmaComponents
import org.kde.kirigami as Kirigami

Item {
    id: imageRow
    required property var modelData
    property var controller
    property var clipboard
    signal clicked
    readonly property string imageName: {
        const tags = modelData.RepoTags || [];
        const digests = modelData.RepoDigests || [];
        if (tags.length && tags[0] !== "<none>:<none>")
            return tags[0];
        if (digests.length)
            return digests[0].split("@")[0];
        return String(modelData.Id || "—").replace(/^sha256:/, "").slice(0, 12);
    }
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
                source: IconNames.image
                Layout.preferredWidth: 20
                Layout.preferredHeight: 20
            }
            PlasmaComponents.Label {
                Layout.fillWidth: true
                text: imageRow.imageName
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
            PlasmaComponents.Label {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                text: Shared.Strings.valueLabel(Shared.Strings.idLabel, String(imageRow.modelData.Id || "").replace(/^sha256:/, "").slice(0, 12) || "—")
                elide: Text.ElideRight
            }
            PlasmaComponents.Label {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                text: Shared.Strings.valueLabel(Shared.Strings.size, ContainerData.formatBytes(imageRow.modelData.Size))
                elide: Text.ElideRight
            }
            UsageTag {
                used: Number(imageRow.modelData.Containers || 0) > 0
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
        onClicked: imageRow.clicked()
    }
}
