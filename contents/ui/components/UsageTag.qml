import QtQuick
import "../shared" as Shared
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid

Tag {
    id: usageTag
    property bool used: false
    readonly property color usageColor: used
        ? (Plasmoid.configuration.usageUsedColor || Kirigami.Theme.positiveTextColor)
        : (Plasmoid.configuration.usageUnusedColor || "#b45309")
    text: used ? Shared.Strings.used : Shared.Strings.unused
    foregroundColor: usageColor
    backgroundColor: Qt.alpha(usageColor, 0.16)
    usageTag: true
}
