import QtQuick
import org.kde.plasma.components 3.0 as PlasmaComponents
import org.kde.kirigami as Kirigami

Rectangle {
    id: tag
    property string text: ""
    property color foregroundColor: Kirigami.Theme.textColor
    property color backgroundColor: Kirigami.Theme.alternateBackgroundColor
    property int fontPixelSize: Kirigami.Theme.smallFont.pixelSize

    implicitWidth: label.implicitWidth + 12
    implicitHeight: label.implicitHeight + 5
    radius: height / 2
    color: backgroundColor

    PlasmaComponents.Label {
        id: label
        anchors.centerIn: parent
        text: tag.text
        color: tag.foregroundColor
        font.pixelSize: tag.fontPixelSize
        font.bold: true
    }
}
