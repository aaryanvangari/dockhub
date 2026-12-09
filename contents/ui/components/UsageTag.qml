import QtQuick
import "../shared" as Shared
import org.kde.kirigami as Kirigami

Tag {
    id: usageTag
    property bool used: false
    readonly property color usageColor: used ? Kirigami.Theme.positiveTextColor : "#b45309"
    text: used ? Shared.Strings.used : Shared.Strings.unused
    foregroundColor: usageColor
    backgroundColor: Qt.alpha(usageColor, 0.16)
}
