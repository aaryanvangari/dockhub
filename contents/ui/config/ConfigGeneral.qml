import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.plasma.configuration
import org.kde.kirigami as Kirigami

Kirigami.ScrollablePage {
    id: page

    property alias cfg_updateInterval: updateIntervalSpin.value
    property alias cfg_terminalProgram: terminalProgramField.text
    property alias cfg_serverOverviewRefreshInterval: serverOverviewRefreshSpin.value
    property alias cfg_tooltipRefreshInterval: tooltipRefreshSpin.value
    property alias cfg_compactBadgeFontSize: badgeFontSizeSpin.value
    property alias cfg_showCompactBadge: compactBadgeCheck.checked
    property alias cfg_compactBadgeStat1: badgeStat1Combo.currentValue
    property alias cfg_compactBadgeStat1Enabled: badgeStat1Check.checked
    property alias cfg_compactBadgeStat2: badgeStat2Combo.currentValue
    property alias cfg_compactBadgeStat2Enabled: badgeStat2Check.checked
    property alias cfg_compactBadgeStat3: badgeStat3Combo.currentValue
    property alias cfg_compactBadgeStat3Enabled: badgeStat3Check.checked
    property alias cfg_usageInterval: usageIntervalSpin.value
    property alias cfg_showServerImages: serverImagesCheck.checked
    property alias cfg_showServerVolumes: serverVolumesCheck.checked
    property alias cfg_servers: serializedServers.text
    property alias cfg_logSize: logSizeComboBox.currentIndex
    property alias cfg_containerLayout: containerLayoutCombo.currentIndex
    property alias cfg_showDetailedMetadataRow: detailedMetadataRowCheck.checked
    property alias cfg_serverLayout: serverLayoutComboBox.currentIndex
    property alias cfg_largeServerStatsInterval: largeServerStatsIntervalSpin.value
    property alias cfg_glancesUpdateInterval: glancesUpdateIntervalSpin.value

    // Plasma may initialize each page with the complete configuration map.
    property string cfg_statusRunningLight: "#16833b"
    property string cfg_statusRunningDark: "#6fe08a"
    property string cfg_statusStoppedLight: "#c62828"
    property string cfg_statusStoppedDark: "#ff7770"
    property string cfg_statusPausedLight: "#a85b00"
    property string cfg_statusPausedDark: "#ffc05c"
    property string cfg_statusRestartingLight: "#1769aa"
    property string cfg_statusRestartingDark: "#74baff"
    property string cfg_statusFailedLight: "#b34a00"
    property string cfg_statusFailedDark: "#ff9a55"
    property string cfg_usageUsedColor: "#16833b"
    property string cfg_usageUnusedColor: "#b45309"
    property string cfg_logBadLight: "#c62828"
    property string cfg_logBadDark: "#ff7770"
    property string cfg_logWarnLight: "#c57b23"
    property string cfg_logWarnDark: "#ffc05c"
    property string cfg_logDimLight: "#1769aa"
    property string cfg_logDimDark: "#74baff"
    property string cfg_glancesResourceUtilizationColorLessThan50: "#27ae60"
    property string cfg_glancesResourceUtilizationColorLessThan75: "#d6a500"
    property string cfg_glancesResourceUtilizationColorLessThan90: "#e87500"
    property string cfg_glancesResourceUtilizationColorGreaterThan90: "#da4453"
    property string cfg_glancesLoadColorLessThan_5: "#27ae60"
    property string cfg_glancesLoadColorLessThan0_75: "#d6a500"
    property string cfg_glancesLoadColorLessThan1: "#e87500"
    property string cfg_glancesLoadColorGreaterThan1: "#da4453"
    property string cfg_statusRunningLightDefault: "#16833b"
    property string cfg_statusRunningDarkDefault: "#6fe08a"
    property string cfg_statusStoppedLightDefault: "#c62828"
    property string cfg_statusStoppedDarkDefault: "#ff7770"
    property string cfg_statusPausedLightDefault: "#a85b00"
    property string cfg_statusPausedDarkDefault: "#ffc05c"
    property string cfg_statusRestartingLightDefault: "#1769aa"
    property string cfg_statusRestartingDarkDefault: "#74baff"
    property string cfg_statusFailedLightDefault: "#b34a00"
    property string cfg_statusFailedDarkDefault: "#ff9a55"
    property string cfg_usageUsedColorDefault: "#16833b"
    property string cfg_usageUnusedColorDefault: "#b45309"
    property string cfg_logBadLightDefault: "#c62828"
    property string cfg_logBadDarkDefault: "#ff7770"
    property string cfg_logWarnLightDefault: "#c57b23"
    property string cfg_logWarnDarkDefault: "#ffc05c"
    property string cfg_logDimLightDefault: "#1769aa"
    property string cfg_logDimDarkDefault: "#74baff"
    property string cfg_glancesResourceUtilizationColorLessThan50Default: "#27ae60"
    property string cfg_glancesResourceUtilizationColorLessThan75Default: "#d6a500"
    property string cfg_glancesResourceUtilizationColorLessThan90Default: "#e87500"
    property string cfg_glancesResourceUtilizationColorGreaterThan90Default: "#da4453"
    property string cfg_glancesLoadColorLessThan_5Default: "#27ae60"
    property string cfg_glancesLoadColorLessThan0_75Default: "#d6a500"
    property string cfg_glancesLoadColorLessThan1Default: "#e87500"
    property string cfg_glancesLoadColorGreaterThan1Default: "#da4453"

    property int cfg_updateIntervalDefault: 30
    property string cfg_terminalProgramDefault: "konsole"
    property int cfg_serverOverviewRefreshIntervalDefault: 45
    property int cfg_tooltipRefreshIntervalDefault: 10
    property int cfg_compactBadgeFontSizeDefault: 9
    property bool cfg_showCompactBadgeDefault: true
    property string cfg_compactBadgeStat1Default: "running"
    property bool cfg_compactBadgeStat1EnabledDefault: true
    property string cfg_compactBadgeStat2Default: "stopped"
    property bool cfg_compactBadgeStat2EnabledDefault: true
    property string cfg_compactBadgeStat3Default: "all"
    property bool cfg_compactBadgeStat3EnabledDefault: true
    property int cfg_usageIntervalDefault: 5
    property bool cfg_showServerImagesDefault: false
    property bool cfg_showServerVolumesDefault: false
    property string cfg_serversDefault: "[]"
    property int cfg_logSizeDefault: 1
    property string cfg_connectionTypeDefault: "[]"
    property string cfg_connectionType: ""
    property int cfg_containerLayoutDefault: 1
    property bool cfg_showDetailedMetadataRowDefault: true
    property int cfg_serverLayoutDefault: 0
    property int cfg_largeServerStatsIntervalDefault: 120
    property int cfg_glancesUpdateIntervalDefault: 10

    readonly property string generalLabel: i18n("General")
    readonly property string refreshDashboardEveryLabel: i18n("Refresh dashboard every")
    readonly property string terminalProgramLabel: i18n("Terminal command")
    readonly property string terminalProgramHelp: i18n("Enter the terminal executable and any launch arguments. DockHub appends -e and the shell command; the terminal must support -e.")
    readonly property string testedTerminalExamplesLabel: i18n("Tested examples")
    readonly property string testedTerminalExamples: "konsole\nxterm\n/snap/bin/ghostty --gtk-single-instance=true\n/usr/bin/flatpak run --branch=master --arch=x86_64 --command=kwi org.kde.kwi"
    readonly property string refreshServerOverviewEveryLabel: i18n("Refresh server overview every")
    readonly property string tooltipSectionLabel: i18n("Tooltip")
    readonly property string refreshTooltipEveryLabel: i18n("Refresh tooltip stats every")
    readonly property string badgesSectionLabel: i18n("Badges")
    readonly property string compactBadgeEnabledLabel: i18n("Enable compact badges")
    readonly property string compactBadgeFontSizeLabel: i18n("Badge font size")
    readonly property string badgeStat1EnabledLabel: i18n("Show badge 1")
    readonly property string badgeStat2EnabledLabel: i18n("Show badge 2")
    readonly property string badgeStat3EnabledLabel: i18n("Show badge 3")
    readonly property var badgeStatOptions: [
        { label: i18n("Running"), value: "running" },
        { label: i18n("Stopped"), value: "stopped" },
        { label: i18n("Paused"), value: "paused" },
        { label: i18n("Restarting"), value: "restarting" },
        { label: i18n("Failed"), value: "failed" },
        { label: i18n("All"), value: "all" }
    ]
    readonly property string refreshUsageEveryLabel: i18n("Refresh usage every")
    readonly property string secondsSuffix: i18n(" seconds")
    readonly property string serverLabel: i18n("Server")
    readonly property string extraServerCallsNote: i18n("Showing Images and Volumes adds API calls to each server overview refresh.")
    readonly property string imagesLabel: i18n("Images")
    readonly property string volumesLabel: i18n("Volumes")
    readonly property string logSizeFontLabel: i18n("Font size")
    readonly property string logSizeSmaller: i18n("Smaller")
    readonly property string logSizeSmall: i18n("Small")
    readonly property string logSizeMedium: i18n("Medium")
    readonly property string logSizeLarge: i18n("Large")
    readonly property string logsLabel: i18n("Logs")
    readonly property string containersLabel: i18n("Containers")
    readonly property string containerLayoutLabel: i18n("Container layout")
    readonly property var containerLayoutOptions: [i18n("Standard"), i18n("Modern")]
    readonly property string detailedMetadataRowLabel: i18n("Enable detailed meta data row")
    readonly property string detailedMetadataRowHelp: i18n("Shows ID, IP, Network names, Mounts and Port Mappings. Click an item to copy its details.")
    readonly property string serverLayoutLabel: i18n("Server Layout")
    readonly property string serverLayoutTwoColumns: i18n("2 Columns")
    readonly property string serverLayoutThreeColumns: i18n("3 Columns")
    readonly property string serverLayoutIcons: i18n("Overview")
    readonly property string largeServerStatsIntervalLabel: i18n("Refresh stats for large servers every")
    readonly property string largeServerStatsWarning: i18n("Less frequent updates reduce network traffic and server load,\n but container statistics may become less current.\n Expanding a container still refreshes its statistics every 5 seconds.")
    readonly property string glancesLabel: i18n("Glances")
    readonly property string glancesRefreshLabel: i18n("Refresh Glances every")

    ColumnLayout {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.right: parent.right
        spacing: Kirigami.Units.largeSpacing

        Kirigami.FormLayout {
            Layout.fillWidth: true

            Kirigami.Separator {
                Kirigami.FormData.isSection: true
                Kirigami.FormData.label: page.generalLabel
            }

            QQC2.SpinBox {
                id: updateIntervalSpin
                Kirigami.FormData.label: page.refreshDashboardEveryLabel
                from: 1
                to: 3600
                editable: true

                textFromValue: function(value) {
                    return value + page.secondsSuffix;
                }

                valueFromText: function(text) {
                    return parseInt(text);
                }
            }

            QQC2.TextField {
                id: terminalProgramField
                Kirigami.FormData.label: page.terminalProgramLabel
                placeholderText: "konsole"
            }

            QQC2.Label {
                text: page.terminalProgramHelp
                font: Kirigami.Theme.smallFont
                wrapMode: Text.WordWrap
                opacity: 0.75
                Layout.fillWidth: true
            }

            QQC2.Label {
                text: page.testedTerminalExamplesLabel
                font.bold: true
                Layout.fillWidth: true
            }

            QQC2.Label {
                text: page.testedTerminalExamples
                font.family: "monospace"
                font.pixelSize: Kirigami.Theme.smallFont.pixelSize
                wrapMode: Text.WordWrap
                opacity: 0.75
                Layout.fillWidth: true
            }

            QQC2.SpinBox {
                id: usageIntervalSpin
                Kirigami.FormData.label: page.refreshUsageEveryLabel
                from: 1
                to: 3600
                editable: true

                textFromValue: function(value) {
                    return value + page.secondsSuffix;
                }

                valueFromText: function(text) {
                    return parseInt(text);
                }
            }

            Kirigami.Separator {
                Kirigami.FormData.isSection: true
                Kirigami.FormData.label: page.containersLabel
            }

            QQC2.ComboBox {
                id: containerLayoutCombo
                Kirigami.FormData.label: page.containerLayoutLabel
                model: page.containerLayoutOptions
            }

            RowLayout {
                Kirigami.FormData.label: " "
                spacing: Kirigami.Units.largeSpacing

                QQC2.CheckBox {
                    id: detailedMetadataRowCheck
                    text: page.detailedMetadataRowLabel
                }
            }

            QQC2.Label {
                text: page.detailedMetadataRowHelp
                font: Kirigami.Theme.smallFont
                wrapMode: Text.WordWrap
                opacity: 0.75
                Layout.fillWidth: true
            }

            QQC2.SpinBox {
                id: largeServerStatsIntervalSpin
                Kirigami.FormData.label: page.largeServerStatsIntervalLabel
            
                from: 15
                to: 3600
                editable: true
            
                textFromValue: function(value) {
                    return value + page.secondsSuffix;
                }
            
                valueFromText: function(text) {
                    return parseInt(text);
                }
            }
            
            QQC2.Label {
                text: page.largeServerStatsWarning
                font: Kirigami.Theme.smallFont
                wrapMode: Text.WordWrap
                opacity: 0.75
            
                Layout.fillWidth: true
            }

            Kirigami.Separator {
                Kirigami.FormData.isSection: true
                Kirigami.FormData.label: page.serverLabel
            }

            QQC2.SpinBox {
                id: serverOverviewRefreshSpin
                Kirigami.FormData.label: page.refreshServerOverviewEveryLabel
                from: 1
                to: 3600
                editable: true

                textFromValue: function(value) {
                    return value + page.secondsSuffix;
                }

                valueFromText: function(text) {
                    return parseInt(text);
                }
            }

            QQC2.ComboBox {
                id: serverLayoutComboBox
                Kirigami.FormData.label: page.serverLayoutLabel

                model: [
                    page.serverLayoutIcons,
                    page.serverLayoutTwoColumns,
                    page.serverLayoutThreeColumns   
                ]
            }

            RowLayout {
                Kirigami.FormData.label: " "
                spacing: Kirigami.Units.largeSpacing

                QQC2.CheckBox {
                    id: serverImagesCheck
                    text: page.imagesLabel
                }

                QQC2.CheckBox {
                    id: serverVolumesCheck
                    text: page.volumesLabel
                }
            }
            
            QQC2.Label {
                text: page.extraServerCallsNote
                font: Kirigami.Theme.smallFont
                wrapMode: Text.WordWrap
                opacity: 0.75
            }

            Kirigami.Separator {
                Kirigami.FormData.isSection: true
                Kirigami.FormData.label: page.glancesLabel
            }

            QQC2.SpinBox {
                id: glancesUpdateIntervalSpin
                Kirigami.FormData.label: page.glancesRefreshLabel
                from: 1
                to: 3600
                editable: true

                textFromValue: function(value) {
                    return value + page.secondsSuffix;
                }

                valueFromText: function(text) {
                    return parseInt(text);
                }
            }

            Kirigami.Separator {
                Kirigami.FormData.isSection: true
                Kirigami.FormData.label: page.tooltipSectionLabel
            }

            QQC2.SpinBox {
                id: tooltipRefreshSpin
                Kirigami.FormData.label: page.refreshTooltipEveryLabel
                from: 1
                to: 3600
                editable: true

                textFromValue: function(value) {
                    return value + page.secondsSuffix;
                }

                valueFromText: function(text) {
                    return parseInt(text);
                }
            }

            Kirigami.Separator {
                Kirigami.FormData.isSection: true
                Kirigami.FormData.label: page.badgesSectionLabel
            }

            RowLayout {
                Kirigami.FormData.label: " "
                spacing: Kirigami.Units.smallSpacing

                QQC2.CheckBox {
                    id: compactBadgeCheck
                    text: page.compactBadgeEnabledLabel
                }
            }

            QQC2.SpinBox {
                id: badgeFontSizeSpin
                Kirigami.FormData.label: page.compactBadgeFontSizeLabel
                visible: compactBadgeCheck.checked
                from: 6
                to: 12
                editable: true
            }

            RowLayout {
                Kirigami.FormData.label: " "
                visible: compactBadgeCheck.checked
                spacing: Kirigami.Units.smallSpacing

                QQC2.CheckBox {
                    id: badgeStat1Check
                    text: page.badgeStat1EnabledLabel
                }
                QQC2.ComboBox {
                    id: badgeStat1Combo
                    Layout.fillWidth: true
                    enabled: badgeStat1Check.checked
                    model: page.badgeStatOptions
                    textRole: "label"
                    valueRole: "value"
                }
            }

            RowLayout {
                Kirigami.FormData.label: " "
                visible: compactBadgeCheck.checked
                spacing: Kirigami.Units.smallSpacing

                QQC2.CheckBox {
                    id: badgeStat2Check
                    text: page.badgeStat2EnabledLabel
                }
                QQC2.ComboBox {
                    id: badgeStat2Combo
                    Layout.fillWidth: true
                    enabled: badgeStat2Check.checked
                    model: page.badgeStatOptions
                    textRole: "label"
                    valueRole: "value"
                }
            }

            RowLayout {
                Kirigami.FormData.label: " "
                visible: compactBadgeCheck.checked
                spacing: Kirigami.Units.smallSpacing

                QQC2.CheckBox {
                    id: badgeStat3Check
                    text: page.badgeStat3EnabledLabel
                }
                QQC2.ComboBox {
                    id: badgeStat3Combo
                    Layout.fillWidth: true
                    enabled: badgeStat3Check.checked
                    model: page.badgeStatOptions
                    textRole: "label"
                    valueRole: "value"
                }
            }

            Kirigami.Separator {
                Kirigami.FormData.isSection: true
                Kirigami.FormData.label: page.logsLabel
            }

            QQC2.ComboBox {
                id: logSizeComboBox
                Kirigami.FormData.label: page.logSizeFontLabel

                model: [
                    page.logSizeSmaller,
                    page.logSizeSmall,
                    page.logSizeMedium,
                    page.logSizeLarge
                ]
            }
        }

        QQC2.TextField {
            id: serializedServers
            visible: false
        }
    }
}
