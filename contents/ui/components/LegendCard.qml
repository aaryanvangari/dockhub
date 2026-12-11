import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components 3.0 as PlasmaComponents
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid

Rectangle {
    property string iconName
    property string label
    property var value
    property bool interactive: true
    property int labelSize: 14
    property int valueSize: 14
    property int labelMaxWidth: 84
    property int rectangleHeight: 34
    signal activated

    implicitHeight: rectangleHeight
    radius: 7
    color: Kirigami.Theme.alternateBackgroundColor
    border.color: Qt.alpha(Kirigami.Theme.textColor, 0.2)

    RowLayout {
        anchors.fill: parent
        anchors.margins: 6
        Layout.alignment: Qt.AlignLeft
        spacing: 4
        Kirigami.Icon {
            source: iconName
            Layout.preferredWidth: 16
            Layout.preferredHeight: 16
        }
        PlasmaComponents.Label {
            text: label
            Layout.preferredWidth: Math.min(implicitWidth, labelMaxWidth)
            Layout.maximumWidth: labelMaxWidth
            elide: Text.ElideRight
            font.pixelSize: labelSize
        }
        PlasmaComponents.Label {
            text: String(value)
            font.bold: true
            font.pixelSize: valueSize
        }
    }
    MouseArea {
        anchors.fill: parent
        enabled: parent.interactive
        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: parent.activated()
    }
}
