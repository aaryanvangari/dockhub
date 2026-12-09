import QtQuick
import QtQuick.Controls as QQC2

QQC2.ScrollBar {
    id: scrollBar
    property var targetFlickable
    property bool transientActive: false

    active: transientActive
    visible: opacity > 0
    opacity: transientActive ? 1 : 0
    interactive: true
    background: Item {}

    Behavior on opacity {
        NumberAnimation {
            duration: 180
        }
    }

    Timer {
        id: hideTimer
        interval: 700
        onTriggered: scrollBar.transientActive = false
    }

    Connections {
        target: scrollBar.targetFlickable
        function onMovementStarted() {
            hideTimer.stop();
            scrollBar.transientActive = true;
        }
        function onMovementEnded() {
            hideTimer.restart();
        }
    }

    onPressedChanged: {
        if (pressed) {
            hideTimer.stop();
            transientActive = true;
        } else {
            hideTimer.restart();
        }
    }
}
