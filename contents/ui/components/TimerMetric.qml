import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components 3.0 as PlasmaComponents
import org.kde.kirigami as Kirigami

Item {
    id: root

    // Seconds between refreshes of the section this timer belongs to.
    property int refreshInterval: 10
    // Epoch milliseconds of the last refresh, or 0 when none happened yet.
    // Must be real: Date.now() exceeds the 32-bit int range.
    property real lastUpdatedTimestamp: 0
    property int size: 24

    implicitWidth: root.size
    implicitHeight: root.size
    Layout.preferredWidth: root.size
    Layout.preferredHeight: root.size
    Layout.alignment: Qt.AlignHCenter

    // Before the first successful refresh, count down from creation time so
    // the timer still cycles instead of showing a static value.
    property real createdTimestamp: Date.now()
    readonly property real referenceTimestamp: root.lastUpdatedTimestamp > 0 ? root.lastUpdatedTimestamp : root.createdTimestamp

    readonly property int intervalMs: Math.max(1, root.refreshInterval) * 1000
    // ms until the next refresh. The modulo keeps it cycling (and restarting
    // when done) even if the scheduled call lands late or fails.
    property real remainingMs: root.intervalMs
    readonly property int secondsLeft: Math.max(1, Math.ceil(root.remainingMs / 1000))
    readonly property real progress: root.remainingMs / root.intervalMs

    readonly property color trackColor: Qt.alpha(Kirigami.Theme.textColor, 0.18)
    readonly property color ringColor: Kirigami.Theme.highlightColor

    function updateCountdown() {
        const elapsed = Math.max(0, Date.now() - root.referenceTimestamp);
        root.remainingMs = root.intervalMs - (elapsed % root.intervalMs);
    }

    onRefreshIntervalChanged: root.updateCountdown()
    // Reset immediately when a refresh lands instead of waiting for the next tick.
    onLastUpdatedTimestampChanged: root.updateCountdown()

    Timer {
        id: countdownTimer
        interval: 1000
        repeat: true
        triggeredOnStart: true
        running: root.visible
        onTriggered: root.updateCountdown()
    }

    Canvas {
        id: timerCanvas
        anchors.fill: parent

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            const cx = width / 2;
            const cy = height / 2;
            const lineWidth = Math.max(1, Math.min(width, height) * 0.1);
            const radius = Math.min(width, height) / 2 - lineWidth / 2 - 0.5;

            ctx.lineWidth = lineWidth;
            ctx.strokeStyle = root.trackColor;
            ctx.beginPath();
            ctx.arc(cx, cy, radius, 0, Math.PI * 2);
            ctx.stroke();

            ctx.strokeStyle = root.ringColor;
            ctx.lineCap = "round";
            ctx.beginPath();
            ctx.arc(cx, cy, radius, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * root.progress);
            ctx.stroke();
        }

        Connections {
            target: root

            function onProgressChanged() {
                timerCanvas.requestPaint();
            }
            function onTrackColorChanged() {
                timerCanvas.requestPaint();
            }
            function onRingColorChanged() {
                timerCanvas.requestPaint();
            }
            function onSizeChanged() {
                timerCanvas.requestPaint();
            }
        }

        Component.onCompleted: requestPaint()
    }

    PlasmaComponents.Label {
        anchors.centerIn: parent
        text: root.secondsLeft
        // font.bold: true
        font.pixelSize: Math.max(6, Math.round(root.size * 0.42))
    }
}
