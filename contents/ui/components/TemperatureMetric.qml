import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components 3.0 as PlasmaComponents
import org.kde.kirigami as Kirigami
import QtQuick.Controls as QQC2
import "../shared" as Shared

ColumnLayout {
    id: root
    property string title: ""
    property real value: NaN
    property string unit: ""
    property int size: 36
    property color indicatorColor: Kirigami.Theme.positiveTextColor
    property bool loading: false
    property real animatedValue: isFinite(value) ? Math.max(0, Math.min(100, value)) : 0
    // Derived sizing — everything scales proportionally from `size`
    property real chartRadius: size / 3
    property int lineWidth: 2
    property int valueFontSize: Math.max(6, size / 6)
    Behavior on animatedValue {
        NumberAnimation {
            duration: 350
        }
    }
    spacing: 3

    Item {
        Layout.alignment: Qt.AlignHCenter
        Layout.preferredWidth: root.size
        Layout.preferredHeight: root.size
        Canvas {
            id: chartCanvas
            anchors.fill: parent
            onPaint: {
                const ctx = getContext("2d");
                ctx.reset();
                const cx = width / 2, cy = height / 2, radius = root.chartRadius;
                ctx.lineWidth = root.lineWidth;
                ctx.strokeStyle = Qt.alpha(Kirigami.Theme.textColor, 0.18);
                ctx.beginPath();
                ctx.arc(cx, cy, radius, 0, Math.PI * 2);
                ctx.stroke();
                if (isFinite(root.value)) {
                    ctx.strokeStyle = root.indicatorColor;
                    ctx.lineCap = "round";
                    ctx.beginPath();
                    ctx.arc(cx, cy, radius, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * root.animatedValue / 100);
                    ctx.stroke();
                }
            }
            Connections {
                target: root
                function onAnimatedValueChanged() {
                    chartCanvas.requestPaint();
                }
                function onIndicatorColorChanged() {
                    chartCanvas.requestPaint();
                }
            }
            Component.onCompleted: requestPaint()
        }
        PlasmaComponents.Label {
            anchors.centerIn: parent
            text: isFinite(root.value) ? Math.round(root.value) + root.unit : (root.loading ? Shared.Strings.loading : Shared.Strings.metricUnavailable)
            font.pointSize: root.valueFontSize
            QQC2.ToolTip.text: root.title
            QQC2.ToolTip.visible: tempHover.hovered

            HoverHandler {
                id: tempHover
                cursorShape: Qt.PointingHandCursor
            }
        }
    }
}
