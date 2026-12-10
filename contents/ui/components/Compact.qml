import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.plasma.components 3.0 as PlasmaComponents
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import "../IconNames.js" as IconNames

Item {
    id: root

    property var statuses: []
    property var stats: []
    property bool statsLoaded: false
    property bool badgeEnabled: true
    property int badgeFontSize: 9
    property string iconName: IconNames.app

    signal activated()

    implicitWidth: compactBadge.visible
        ? Math.max(compactButton.implicitWidth, compactBadge.implicitWidth)
        : compactButton.implicitWidth
    implicitHeight: compactButton.implicitHeight

    function badgeValue(status) {
        if (!root.statsLoaded)
            return "…";

        let total = 0;
        for (let i = 0; i < root.stats.length; ++i) {
            const row = root.stats[i];
            if (status === "all") {
                total += Number(row.running || 0) + Number(row.stopped || 0) +
                         Number(row.paused || 0) + Number(row.restarting || 0) +
                         Number(row.failed || 0);
            } else {
                total += Number(row[status] || 0);
            }
        }
        return String(total);
    }

    function badgeColor(status) {
        const darkTheme = Kirigami.Theme.backgroundColor.hsvValue < 0.5;
        const suffix = darkTheme ? "Dark" : "Light";
        switch (status) {
        case "running": return Plasmoid.configuration["statusRunning" + suffix] || (darkTheme ? "#6fe08a" : "#16833b");
        case "stopped": return Plasmoid.configuration["statusStopped" + suffix] || (darkTheme ? "#ff7770" : "#c62828");
        case "paused": return Plasmoid.configuration["statusPaused" + suffix] || (darkTheme ? "#ffc05c" : "#a85b00");
        case "restarting": return Plasmoid.configuration["statusRestarting" + suffix] || (darkTheme ? "#74baff" : "#1769aa");
        case "failed": return Plasmoid.configuration["statusFailed" + suffix] || (darkTheme ? "#ff9a55" : "#b34a00");
        default: return Kirigami.Theme.textColor;
        }
    }

    PlasmaComponents.ToolButton {
        id: compactButton
        anchors.fill: parent
        icon.name: root.iconName
        icon.width: Kirigami.Units.iconSizes.large
        icon.height: Kirigami.Units.iconSizes.large
        display: QQC2.AbstractButton.IconOnly
        onClicked: root.activated()
    }

    Rectangle {
        id: compactBadge
        visible: root.badgeEnabled && root.statuses.length > 0
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        implicitWidth: badgeContent.implicitWidth + Kirigami.Units.smallSpacing
        implicitHeight: badgeContent.implicitHeight + 2
        radius: height / 2
        color: Qt.alpha(Kirigami.Theme.backgroundColor, 0.94)
        border.width: 1
        border.color: Qt.alpha(Kirigami.Theme.textColor, Kirigami.Theme.frameContrast)

        RowLayout {
            id: badgeContent
            x: Kirigami.Units.smallSpacing / 2
            y: 1
            width: implicitWidth
            height: implicitHeight
            spacing: 0

            Repeater {
                model: Math.max(0, root.statuses.length * 2 - 1)
                delegate: PlasmaComponents.Label {
                    required property int index
                    readonly property string status: index % 2 === 0
                        ? root.statuses[Math.floor(index / 2)] : ""
                    text: index % 2 === 0 ? root.badgeValue(status) : "-"
                    color: index % 2 === 0 ? root.badgeColor(status) : Kirigami.Theme.disabledTextColor
                    font.pixelSize: Math.max(6, Math.min(12, root.badgeFontSize))
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }
    }
}
