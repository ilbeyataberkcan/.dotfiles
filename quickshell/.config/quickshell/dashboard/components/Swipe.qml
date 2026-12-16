// Makes a notification card swipeable, by mouse drag or two-finger touchpad swipe: right dismisses it, left opens it.
// `surface` should use `dx` for its position and `fade` for its opacity.
import QtQuick
import qs

Item {
    id: s
    required property Item surface
    property bool canOpen: false
    signal dismissed()
    signal opened()

    readonly property real threshold: 0.35 // fraction of the width a swipe must travel to count
    readonly property int idle: 180        // ms without touchpad events that ends a swipe
    property real dx: 0
    property real wheelDx: 0               // touchpad travel, before resistance
    readonly property real fade: 1 - Math.min(1, Math.abs(dx) / Math.max(1, surface.width)) * 0.85
    readonly property bool leaving: flyOut.running

    // What letting go at `x` does. Left counts only when there is something to open.
    function outcome(x, width) { return x > width * threshold ? "dismiss" : x < -width * threshold && canOpen ? "open" : "cancel" }
    // Left swipes that won't do anything move sluggishly to show it.
    function follow(x) { dx = x < 0 && !canOpen ? x * 0.3 : x }
    function settle() {
        wheelDx = 0
        const o = outcome(dx, surface.width)
        if (o === "cancel") { dx = 0; return }
        flyOut.opens = o === "open"
        flyOut.to = flyOut.opens ? -surface.width : surface.width
        flyOut.start()
    }

    Behavior on dx {
        enabled: !drag.active && !wheelIdle.running && !flyOut.running
        NumberAnimation { duration: Theme.fast; easing.type: Easing.OutCubic }
    }
    NumberAnimation {
        id: flyOut
        property bool opens
        target: s
        property: "dx"
        duration: 140
        easing.type: Easing.InCubic
        onFinished: { restore.start(); opens ? s.opened() : s.dismissed() }
    }
    Timer { id: restore; interval: 60; onTriggered: s.dx = 0 } // some notifications stay after being opened
    Timer { id: wheelIdle; interval: s.idle; onTriggered: s.settle() }
    DragHandler {
        id: drag
        parent: s.surface
        target: null
        yAxis.enabled: false
        cursorShape: Qt.ClosedHandCursor
        enabled: !flyOut.running
        onTranslationChanged: if (active) s.follow(translation.x)
        onActiveChanged: if (!active) s.settle()
    }
    WheelHandler { // touchpad swipes arrive as horizontal scroll; mostly vertical scrolling passes through to the list
        parent: s.surface
        target: null
        orientation: Qt.Horizontal
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        blocking: false
        enabled: !flyOut.running && !drag.active
        onWheel: e => {
            const x = e.pixelDelta.x || e.angleDelta.x / 2, y = e.pixelDelta.y || e.angleDelta.y / 2
            if (!wheelIdle.running && Math.abs(x) <= Math.abs(y)) return
            // `inverted` is set under natural scrolling; flipping it back gives the finger direction.
            s.wheelDx -= e.inverted ? -x : x
            wheelIdle.restart()
            s.follow(s.wheelDx)
        }
    }
}
