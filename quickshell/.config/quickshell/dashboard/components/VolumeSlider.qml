// 0-153% (pavucontrol's range) with snap points. `value` is 1.0 = 100%.
// The press and wheel target is taller than the track and covers the level meter below it.
import QtQuick
import qs

Item {
    id: s
    property real value
    property bool muted
    property string label
    property bool wheelLocked // the list around it is being scrolled: let the wheel through
    signal moved(real value)
    readonly property real max: 1.53
    implicitHeight: 16
    activeFocusOnTab: true
    Accessible.role: Accessible.Slider
    Accessible.name: label

    function snap(v) {
        v = Math.max(0, Math.min(max, v))
        return [0.10, 0.25, 0.50, 1.00].find(p => Math.abs(v - p) <= 0.03) ?? Math.round(v * 100) / 100
    }
    // Steps must be able to leave a snap point, so only drags snap within the full 3%.
    function step(d) {
        const v = Math.max(0, Math.min(max, value + d))
        const hit = Math.abs(d) >= 0.05 ? [0.10, 0.25, 0.50, 1.00].find(p => Math.abs(v - p) <= 0.02) : undefined
        moved(hit ?? Math.round(v * 100) / 100)
    }
    Keys.onLeftPressed: step(-0.01)
    Keys.onRightPressed: step(0.01)
    Keys.onPressed: e => {
        if (e.key === Qt.Key_PageUp) step(0.10)
        else if (e.key === Qt.Key_PageDown) step(-0.10)
        else return
        e.accepted = true
    }

    WheelHandler { // counts full notches, so a touchpad's many small events don't race the volume
        property real turned: 0
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        parent: drag
        target: null
        enabled: !s.wheelLocked
        onActiveChanged: turned = 0
        onWheel: e => {
            turned += e.angleDelta.y
            const notches = Math.trunc(turned / 120)
            if (notches) { turned -= notches * 120; s.step(notches * 0.05) }
        }
    }
    HoverHandler { id: over; parent: drag }

    Rectangle { anchors { fill: parent; margins: -4 } radius: Theme.radius; color: Theme.focusFill; visible: s.activeFocus && !drag.pressed && !drag.clicked }
    Rectangle { y: 6; width: parent.width; height: 4; radius: Theme.radiusTrack; color: Theme.inset }
    Rectangle { y: 6; width: thumb.x + 2; height: 4; radius: Theme.radiusTrack; color: s.muted ? Theme.off : Theme.accent }
    Repeater {
        model: [0.10, 0.25, 0.50]
        Rectangle { required property real modelData; x: modelData / s.max * s.width; y: 3; width: 1; height: 10; color: Theme.textMuted }
    }
    Rectangle { x: s.width / s.max; y: 1; width: 2; height: 14; color: Theme.textSecondary }
    Rectangle {
        id: thumb
        x: Math.min(1, s.value / s.max) * (s.width - width); anchors.verticalCenter: parent.verticalCenter
        width: 4; height: over.hovered ? 16 : 12; radius: 1
        Behavior on height { NumberAnimation { duration: Theme.fast } }
        color: Theme.thumb
    }
    MouseArea {
        id: drag
        property bool clicked: false
        anchors { fill: parent; topMargin: -8; bottomMargin: -10; leftMargin: -8; rightMargin: -4 }
        function at(e) { return s.snap((e.x + x) / s.width * s.max) }
        preventStealing: true
        cursorShape: Qt.PointingHandCursor
        onPressed: e => { clicked = true; s.forceActiveFocus(Qt.MouseFocusReason); s.moved(at(e)) }
        onPositionChanged: e => { if (pressed) s.moved(at(e)) }
    }
    onActiveFocusChanged: if (!activeFocus) drag.clicked = false
}
