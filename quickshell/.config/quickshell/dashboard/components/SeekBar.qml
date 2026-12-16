import QtQuick
import qs

Item {
    id: s
    property real position
    property real length
    property string label
    signal seek(real position)
    property real pending: -1 // while dragging, show the drag position and seek once on release
    implicitHeight: 14
    activeFocusOnTab: enabled
    Accessible.role: Accessible.Slider
    Accessible.name: label
    Keys.onLeftPressed: seek(Math.max(0, position - 5))
    Keys.onRightPressed: seek(Math.min(length, position + 5))

    Rectangle { anchors { fill: parent; margins: -3 } radius: Theme.radius; color: Theme.focusFill; visible: s.activeFocus && !area.used }
    Rectangle { y: 5; width: parent.width; height: 4; radius: Theme.radiusTrack; color: Theme.inset }
    Rectangle { y: 5; width: thumb.x + 2; height: 4; radius: Theme.radiusTrack; color: Theme.seekFill; visible: s.length > 0 }
    Rectangle {
        id: thumb
        visible: s.length > 0
        x: s.length > 0 ? Math.max(0, Math.min(1, (s.pending >= 0 ? s.pending : s.position) / s.length)) * (s.width - width) : 0
        y: 1; width: 4; height: 12; radius: 1
        color: Theme.thumb
    }
    MouseArea {
        id: area
        property bool used: false
        anchors.fill: parent
        preventStealing: true
        enabled: s.length > 0
        cursorShape: Qt.PointingHandCursor
        function at(x) { return Math.max(0, Math.min(1, x / width)) * s.length }
        onPressed: e => { used = true; s.forceActiveFocus(Qt.MouseFocusReason); s.pending = at(e.x) }
        onPositionChanged: e => { if (pressed) s.pending = at(e.x) }
        onReleased: { s.seek(s.pending); s.pending = -1 }
        onCanceled: s.pending = -1
    }
    onActiveFocusChanged: if (!activeFocus) area.used = false
}
