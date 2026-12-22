import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components 3.0 as PlasmaComponents
import org.kde.kirigami as Kirigami
import "../shared" as Shared

ColumnLayout {
    id: root
    property string title: ""
    property real value: NaN
    property string subtitle: ""
    property color indicatorColor: Kirigami.Theme.positiveTextColor
    property bool loading: false
    property real animatedValue: isFinite(value) ? Math.max(0, Math.min(100, value)) : 0
    property int labelFontSize: Kirigami.Theme.smallFont.pointSize
    property int titleFontSize: Kirigami.Theme.smallFont.pointSize
    Behavior on animatedValue { NumberAnimation { duration: 350 } }
    spacing: 3
    PlasmaComponents.Label {
        Layout.alignment: Qt.AlignHCenter
        text: root.title
        font.bold: true
        font.pointSize: root.titleFontSize
    }
    Item {
        Layout.alignment: Qt.AlignHCenter
        Layout.preferredWidth: 42
        Layout.preferredHeight: 42
        Canvas {
            id: chartCanvas
            anchors.fill: parent
            onPaint: {
                const ctx = getContext("2d");
                ctx.reset();
                const cx = width / 2, cy = height / 2, radius = 17;
                ctx.lineWidth = 3;
                ctx.strokeStyle = Qt.alpha(Kirigami.Theme.textColor, 0.18);
                ctx.beginPath(); ctx.arc(cx, cy, radius, 0, Math.PI * 2); ctx.stroke();
                if (isFinite(root.value)) {
                    ctx.strokeStyle = root.indicatorColor;
                    ctx.lineCap = "round";
                    ctx.beginPath();
                    ctx.arc(cx, cy, radius, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * root.animatedValue / 100);
                    ctx.stroke();
                }
            }
            Connections { target: root; function onAnimatedValueChanged() { chartCanvas.requestPaint(); } function onIndicatorColorChanged() { chartCanvas.requestPaint(); } }
            Component.onCompleted: requestPaint()
        }
        PlasmaComponents.Label {
            anchors.centerIn: parent
            text: isFinite(root.value) ? Math.round(root.value) + Shared.Strings.percentUnit : (root.loading ? Shared.Strings.loading : Shared.Strings.metricUnavailable)
            font.bold: true
            font.pointSize: 8
        }
    }
    PlasmaComponents.Label {
        Layout.alignment: Qt.AlignHCenter
        visible: root.subtitle !== ""
        text: root.subtitle
        opacity: 0.75
        font.pointSize: root.labelFontSize
    }
}
