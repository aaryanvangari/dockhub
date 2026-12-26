import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.plasma.configuration
import org.kde.kirigami as Kirigami
import org.kde.kquickcontrols

Kirigami.ScrollablePage {
    id: page

    property color cfg_statusRunningLight: "#16833b"
    property color cfg_statusRunningDark: "#6fe08a"
    property color cfg_statusStoppedLight: "#c62828"
    property color cfg_statusStoppedDark: "#ff7770"
    property color cfg_statusPausedLight: "#a85b00"
    property color cfg_statusPausedDark: "#ffc05c"
    property color cfg_statusRestartingLight: "#1769aa"
    property color cfg_statusRestartingDark: "#74baff"
    property color cfg_statusFailedLight: "#b34a00"
    property color cfg_statusFailedDark: "#ff9a55"
    property color cfg_usageUsedColor: "#16833b"
    property color cfg_usageUnusedColor: "#b45309"
    property color cfg_logBadLight: "#c62828"
    property color cfg_logBadDark: "#ff7770"
    property color cfg_logWarnLight: "#c57b23"
    property color cfg_logWarnDark: "#ffc05c"
    property color cfg_logDimLight: "#1769aa"
    property color cfg_logDimDark: "#74baff"
    property string cfg_glancesResourceUtilizationColorLessThan50: "#4aba7a"
    property string cfg_glancesResourceUtilizationColorLessThan75: "#d6a500"
    property string cfg_glancesResourceUtilizationColorLessThan90: "#e87500"
    property string cfg_glancesResourceUtilizationColorGreaterThan90: "#da4453"
    property string cfg_glancesLoadColorLessThan_5: "#4aba7a"
    property string cfg_glancesLoadColorLessThan0_75: "#d6a500"
    property string cfg_glancesLoadColorLessThan1: "#e87500"
    property string cfg_glancesLoadColorGreaterThan1: "#da4453"

    property color cfg_statusRunningLightDefault: "#16833b"
    property color cfg_statusRunningDarkDefault: "#6fe08a"
    property color cfg_statusStoppedLightDefault: "#c62828"
    property color cfg_statusStoppedDarkDefault: "#ff7770"
    property color cfg_statusPausedLightDefault: "#a85b00"
    property color cfg_statusPausedDarkDefault: "#ffc05c"
    property color cfg_statusRestartingLightDefault: "#1769aa"
    property color cfg_statusRestartingDarkDefault: "#74baff"
    property color cfg_statusFailedLightDefault: "#b34a00"
    property color cfg_statusFailedDarkDefault: "#ff9a55"
    property color cfg_usageUsedColorDefault: "#16833b"
    property color cfg_usageUnusedColorDefault: "#b45309"
    property color cfg_logBadLightDefault: "#c62828"
    property color cfg_logBadDarkDefault: "#ff7770"
    property color cfg_logWarnLightDefault: "#c57b23"
    property color cfg_logWarnDarkDefault: "#ffc05c"
    property color cfg_logDimLightDefault: "#1769aa"
    property color cfg_logDimDarkDefault: "#74baff"
    property string cfg_glancesResourceUtilizationColorLessThan50Default: "#4aba7a"
    property string cfg_glancesResourceUtilizationColorLessThan75Default: "#d6a500"
    property string cfg_glancesResourceUtilizationColorLessThan90Default: "#e87500"
    property string cfg_glancesResourceUtilizationColorGreaterThan90Default: "#da4453"
    property string cfg_glancesLoadColorLessThan_5Default: "#4aba7a"
    property string cfg_glancesLoadColorLessThan0_75Default: "#d6a500"
    property string cfg_glancesLoadColorLessThan1Default: "#e87500"
    property string cfg_glancesLoadColorGreaterThan1Default: "#da4453"

    // Plasma initializes each config page with the complete configuration map.
    property int cfg_updateInterval: 30
    property int cfg_updateIntervalDefault: 30
    property string cfg_terminalProgram: "konsole"
    property string cfg_terminalProgramDefault: "konsole"
    property int cfg_serverOverviewRefreshInterval: 45
    property int cfg_serverOverviewRefreshIntervalDefault: 45
    property int cfg_tooltipRefreshInterval: 10
    property int cfg_tooltipRefreshIntervalDefault: 10
    property bool cfg_showCompactBadge: true
    property bool cfg_showCompactBadgeDefault: true
    property int cfg_compactBadgeFontSize: 9
    property int cfg_compactBadgeFontSizeDefault: 9
    property string cfg_compactBadgeStat1: "running"
    property string cfg_compactBadgeStat1Default: "running"
    property bool cfg_compactBadgeStat1Enabled: true
    property bool cfg_compactBadgeStat1EnabledDefault: true
    property string cfg_compactBadgeStat2: "stopped"
    property string cfg_compactBadgeStat2Default: "stopped"
    property bool cfg_compactBadgeStat2Enabled: true
    property bool cfg_compactBadgeStat2EnabledDefault: true
    property string cfg_compactBadgeStat3: "all"
    property string cfg_compactBadgeStat3Default: "all"
    property bool cfg_compactBadgeStat3Enabled: true
    property bool cfg_compactBadgeStat3EnabledDefault: true
    property int cfg_usageInterval: 5
    property int cfg_usageIntervalDefault: 5
    property bool cfg_showServerImages: false
    property bool cfg_showServerImagesDefault: false
    property bool cfg_showServerVolumes: false
    property bool cfg_showServerVolumesDefault: false
    property string cfg_servers: "[]"
    property string cfg_serversDefault: "[]"
    property string cfg_connectionType: "[]"
    property string cfg_connectionTypeDefault: "[]"
    property int cfg_logSize: 1
    property int cfg_logSizeDefault: 1
    property int cfg_containerLayout: 1
    property int cfg_containerLayoutDefault: 1
    property bool cfg_showDetailedMetadataRow: true
    property bool cfg_showDetailedMetadataRowDefault: true
    property int cfg_serverLayout: 1
    property int cfg_serverLayoutDefault: 1
    property int cfg_largeServerStatsInterval: 120
    property int cfg_largeServerStatsIntervalDefault: 120
    property int cfg_glancesUpdateInterval: 10
    property int cfg_glancesUpdateIntervalDefault: 10

    readonly property string statusColorsLabel: i18n("Container status colors")
    readonly property string usageTagColorsLabel: i18n("Usage tag colors")
    readonly property string usedLabel: i18n("Used")
    readonly property string unusedLabel: i18n("Unused")
    readonly property string colorFormatHelp: i18n("Enter a Qt color name or hexadecimal color, such as #16833b or #aabbccdd.")
    readonly property string lightThemeLabel: i18n("Light")
    readonly property string darkThemeLabel: i18n("Dark")
    readonly property string runningLabel: i18n("Running")
    readonly property string stoppedLabel: i18n("Stopped")
    readonly property string pausedLabel: i18n("Paused")
    readonly property string restartingLabel: i18n("Restarting")
    readonly property string failedLabel: i18n("Failed")
    readonly property string logsColorsLabel: i18n("Logs colors")
    readonly property string badLabel: i18n("Bad")
    readonly property string warnLabel: i18n("Warn")
    readonly property string dimLabel: i18n("Dim")
    readonly property string glancesColorsLabel: i18n("Glances colors")
    readonly property string glancesResourceUtilizationLabel: i18n("Resources Utilization")
    readonly property string glancesLoadLabel: i18n("Load")
    readonly property string glancesResourceUtilizationLessThan50Label: i18n("Less than 50")
    readonly property string glancesResourceUtilizationLessThan75Label: i18n("Less than 75")
    readonly property string glancesResourceUtilizationLessThan90Label: i18n("Less than 90")
    readonly property string glancesResourceUtilizationGreaterThan90Label: i18n("Greater than 90")
    readonly property string glancesLoadLessThan50Label: i18n("Less than .50")
    readonly property string glancesLoadLessThan75Label: i18n("Less than .75")
    readonly property string glancesLoadLessThan1Label: i18n("Less than 1")
    readonly property string glancesLoadGreaterThan1Label: i18n("Greater than 1")

    ColumnLayout {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top

        Kirigami.FormLayout {
            Layout.fillWidth: true

            Kirigami.Separator {
                Kirigami.FormData.isSection: true
                Kirigami.FormData.label: page.statusColorsLabel
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 5
                columnSpacing: Kirigami.Units.largeSpacing * 2
                rowSpacing: Kirigami.Units.largeSpacing

                ColumnLayout {
                    Layout.fillWidth: true
                    QQC2.Label { text: page.runningLabel; font.bold: true }
                    RowLayout {
                        ColumnLayout {
                            Layout.fillWidth: true
                            QQC2.Label { text: page.lightThemeLabel }
                            ColorButton {
                                id: runningLight
                                color: page.cfg_statusRunningLight
                                onColorChanged: page.cfg_statusRunningLight = color
                            }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            QQC2.Label { text: page.darkThemeLabel }
                            ColorButton {
                                id: runningDark
                                color: page.cfg_statusRunningDark
                                onColorChanged: page.cfg_statusRunningDark = color
                            }
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    QQC2.Label { text: page.stoppedLabel; font.bold: true }
                    RowLayout {
                        ColumnLayout {
                            Layout.fillWidth: true
                            QQC2.Label { text: page.lightThemeLabel }
                            ColorButton {
                                id: stoppedLight
                                color: page.cfg_statusStoppedLight
                                onColorChanged: page.cfg_statusStoppedLight = color
                            }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            QQC2.Label { text: page.darkThemeLabel }
                            ColorButton {
                                id: stoppedDark
                                color: page.cfg_statusStoppedDark
                                onColorChanged: page.cfg_statusStoppedDark = color
                            }
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    QQC2.Label { text: page.pausedLabel; font.bold: true }
                    RowLayout {
                        ColumnLayout {
                            Layout.fillWidth: true
                            QQC2.Label { text: page.lightThemeLabel }
                            ColorButton {
                                id: pausedLight
                                color: page.cfg_statusPausedLight
                                onColorChanged: page.cfg_statusPausedLight = color
                            }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            QQC2.Label { text: page.darkThemeLabel }
                            ColorButton {
                                id: pausedDark
                                color: page.cfg_statusPausedDark
                                onColorChanged: page.cfg_statusPausedDark = color
                            }
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    QQC2.Label { text: page.restartingLabel; font.bold: true }
                    RowLayout {
                        ColumnLayout {
                            Layout.fillWidth: true
                            QQC2.Label { text: page.lightThemeLabel }
                            ColorButton {
                                id: restartingLight
                                color: page.cfg_statusRestartingLight
                                onColorChanged: page.cfg_statusRestartingLight = color
                            }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            QQC2.Label { text: page.darkThemeLabel }
                            ColorButton {
                                id: restartingDark
                                color: page.cfg_statusRestartingDark
                                onColorChanged: page.cfg_statusRestartingDark = color
                            }
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    QQC2.Label { text: page.failedLabel; font.bold: true }
                    RowLayout {
                        ColumnLayout {
                            Layout.fillWidth: true
                            QQC2.Label { text: page.lightThemeLabel }
                            ColorButton {
                                id: failedLight
                                color: page.cfg_statusFailedLight
                                onColorChanged: page.cfg_statusFailedLight = color
                            }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            QQC2.Label { text: page.darkThemeLabel }
                            ColorButton {
                                id: failedDark
                                color: page.cfg_statusFailedDark
                                onColorChanged: page.cfg_statusFailedDark = color
                            }
                        }
                    }
                }
            }

            Kirigami.Separator {
                Kirigami.FormData.isSection: true
                Kirigami.FormData.label: page.usageTagColorsLabel
            }

            RowLayout {
                spacing: Kirigami.Units.largeSpacing
                RowLayout {
                    Layout.fillWidth: true
                    QQC2.Label {
                        text: page.usedLabel
                    }
                    ColorButton {
                        id: usedColor
                        color: page.cfg_usageUsedColor
                        onColorChanged: page.cfg_usageUsedColor = color
                    }
                }
                RowLayout {
                    Layout.fillWidth: true
                    QQC2.Label {
                        text: page.unusedLabel
                    }
                    ColorButton {
                        id: unusedColor
                        color: page.cfg_usageUnusedColor
                        onColorChanged: page.cfg_usageUnusedColor = color
                    }
                }
            }

            QQC2.Label {
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                opacity: 0.75
                text: page.colorFormatHelp
            }

            Kirigami.Separator {
                Kirigami.FormData.isSection: true
                Kirigami.FormData.label: page.logsColorsLabel
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 5
                columnSpacing: Kirigami.Units.largeSpacing * 2
                rowSpacing: Kirigami.Units.largeSpacing

                ColumnLayout {
                    Layout.fillWidth: true
                    QQC2.Label { text: page.badLabel; font.bold: true }
                    RowLayout {
                        ColumnLayout {
                            Layout.fillWidth: true
                            QQC2.Label { text: page.lightThemeLabel }
                            ColorButton {
                                id: badLight
                                color: page.cfg_logBadLight
                                onColorChanged: page.cfg_logBadLight = color
                            }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            QQC2.Label { text: page.darkThemeLabel }
                            ColorButton {
                                id: badDark
                                color: page.cfg_logBadDark
                                onColorChanged: page.cfg_logBadDark = color
                            }
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    QQC2.Label { text: page.warnLabel; font.bold: true }
                    RowLayout {
                        ColumnLayout {
                            Layout.fillWidth: true
                            QQC2.Label { text: page.lightThemeLabel }
                            ColorButton {
                                id: warnLight
                                color: page.cfg_logWarnLight
                                onColorChanged: page.cfg_logWarnLight = color
                            }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            QQC2.Label { text: page.darkThemeLabel }
                            ColorButton {
                                id: warnDark
                                color: page.cfg_logWarnDark
                                onColorChanged: page.cfg_logWarnDark = color
                            }
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    QQC2.Label { text: page.dimLabel; font.bold: true }
                    RowLayout {
                        ColumnLayout {
                            Layout.fillWidth: true
                            QQC2.Label { text: page.lightThemeLabel }
                            ColorButton {
                                id: dimLight
                                color: page.cfg_logDimLight
                                onColorChanged: page.cfg_logDimLight = color
                            }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            QQC2.Label { text: page.darkThemeLabel }
                            ColorButton {
                                id: dimDark
                                color: page.cfg_logDimDark
                                onColorChanged: page.cfg_logDimDark = color
                            }
                        }
                    }
                }
            }

            Kirigami.Separator {
                Kirigami.FormData.isSection: true
                Kirigami.FormData.label: page.glancesColorsLabel
            }

            QQC2.Label {
                Layout.fillWidth: true
                text: page.glancesResourceUtilizationLabel
                font.bold: true
            }
            
            RowLayout {
                spacing: Kirigami.Units.largeSpacing
                RowLayout {
                    Layout.fillWidth: true
                    QQC2.Label {
                        text: page.glancesResourceUtilizationLessThan50Label
                    }
                    ColorButton {
                        id: resourceUtilizationLessThan50
                        color: page.cfg_glancesResourceUtilizationColorLessThan50
                        onColorChanged: page.cfg_glancesResourceUtilizationColorLessThan50 = color
                    }
                }
                RowLayout {
                    Layout.fillWidth: true
                    QQC2.Label {
                        text: page.glancesResourceUtilizationLessThan75Label
                    }
                    ColorButton {
                        id: resourceUtilizationLessThan75
                        color: page.cfg_glancesResourceUtilizationColorLessThan75
                        onColorChanged: page.cfg_glancesResourceUtilizationColorLessThan75 = color
                    }
                }
                RowLayout {
                    Layout.fillWidth: true
                    QQC2.Label {
                        text: page.glancesResourceUtilizationLessThan90Label
                    }
                    ColorButton {
                        id: resourceUtilizationLessThan90
                        color: page.cfg_glancesResourceUtilizationColorLessThan90
                        onColorChanged: page.cfg_glancesResourceUtilizationColorLessThan90 = color
                    }
                }
                RowLayout {
                    Layout.fillWidth: true
                    QQC2.Label {
                        text: page.glancesResourceUtilizationGreaterThan90Label
                    }
                    ColorButton {
                        id: resourceUtilizationGreaterThan90
                        color: page.cfg_glancesResourceUtilizationColorGreaterThan90
                        onColorChanged: page.cfg_glancesResourceUtilizationColorGreaterThan90 = color
                    }
                }
            }

            QQC2.Label {
                Layout.fillWidth: true
                text: page.glancesLoadLabel
                font.bold: true
            }
            
            RowLayout {
                spacing: Kirigami.Units.largeSpacing
                RowLayout {
                    Layout.fillWidth: true
                    QQC2.Label {
                        text: page.glancesLoadLessThan50Label
                    }
                    ColorButton {
                        id: loadLessThan50
                        color: page.cfg_glancesLoadColorLessThan_5
                        onColorChanged: page.cfg_glancesLoadColorLessThan_5 = color
                    }
                }
                RowLayout {
                    Layout.fillWidth: true
                    QQC2.Label {
                        text: page.glancesLoadLessThan75Label
                    }
                    ColorButton {
                        id: loadLessThan75
                        color: page.cfg_glancesLoadColorLessThan0_75
                        onColorChanged: page.cfg_glancesLoadColorLessThan0_75 = color
                    }
                }
                RowLayout {
                    Layout.fillWidth: true
                    QQC2.Label {
                        text: page.glancesLoadLessThan1Label
                    }
                    ColorButton {
                        id: loadLessThan1
                        color: page.cfg_glancesLoadColorLessThan1
                        onColorChanged: page.cfg_glancesLoadColorLessThan1 = color
                    }
                }
                RowLayout {
                    Layout.fillWidth: true
                    QQC2.Label {
                        text: page.glancesLoadGreaterThan1Label
                    }
                    ColorButton {
                        id: loadGreaterThan1
                        color: page.cfg_glancesLoadColorGreaterThan1
                        onColorChanged: page.cfg_glancesLoadColorGreaterThan1 = color
                    }
                }
            }
        }
    }
}
