import QtQuick
import org.kde.plasma.components 3.0 as PlasmaComponents
import org.kde.kirigami as Kirigami

Rectangle {
    id: tag
    property string text: ""
    property color foregroundColor: Kirigami.Theme.textColor
    property color backgroundColor: Kirigami.Theme.alternateBackgroundColor
    property int fontPixelSize: Kirigami.Theme.smallFont.pixelSize
    property bool usageTag: false
    property int portMappingsWidth: 8
    property int portMappingsHeight: 3
    property int usageTagWidth: 12
    property int usageTagHeight: 5
    property int extraWidth: usageTag ? usageTagWidth : portMappingsWidth
    property int extraHeight: usageTag ? usageTagHeight : portMappingsHeight

    implicitWidth: label.implicitWidth + extraWidth
    implicitHeight: label.implicitHeight + extraHeight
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
