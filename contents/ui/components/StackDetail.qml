import QtQuick
import "../shared" as Shared
import "../IconNames.js" as IconNames
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.plasma.components 3.0 as PlasmaComponents
import org.kde.kirigami as Kirigami

Flickable {
    id: stackRow
    required property var modelData
    property var controller
    property var clipboard
    property var shellLauncher
    contentWidth: width
    contentHeight: content.implicitHeight
    clip: true

    ColumnLayout {
        id: content
        width: stackRow.width
        spacing: 8

        ColumnLayout {
            Layout.fillWidth: true
            width: parent.width
            spacing: 0

            Repeater {
                model: modelData.containerItems || []
                delegate: Item {
                    required property var modelData
                    Layout.fillWidth: true
                    implicitHeight: containerItem.implicitHeight
                    ContainerListItem {
                        id: containerItem
                        width: parent.width
                        modelData: parent.modelData
                        controller: stackRow.controller
                        clipboard: stackRow.clipboard
                        shellLauncher: stackRow.shellLauncher
                    }
                }
            }
        }
    }
    QQC2.ScrollBar.vertical: DetailScrollBar {
        targetFlickable: stackRow
    }
}
