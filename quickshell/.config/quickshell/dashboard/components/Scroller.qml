// Vertical scroll area with the design's thin thumb in the tile's right padding.
import QtQuick
import qs

Flickable {
    id: f
    default property alias items: col.data
    property alias spacing: col.spacing
    contentWidth: width
    contentHeight: col.implicitHeight
    boundsBehavior: Flickable.StopAtBounds
    clip: true
    interactive: contentHeight > height
    // True until the wheel rests, so that a slider moving under the pointer doesn't take over a scroll in progress.
    readonly property bool scrolling: rest.running
    Timer { id: rest; interval: 350 }
    WheelHandler { target: null; blocking: false; enabled: f.interactive; acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad; onWheel: rest.restart() }
    Column { id: col; width: f.width - (f.interactive ? 10 : 0) }
    MouseArea { // wider than the thumb it moves
        id: bar
        parent: f
        visible: f.interactive
        anchors { right: parent.right; top: parent.top; bottom: parent.bottom }
        width: 12
        hoverEnabled: true
        preventStealing: true
        function go(y) { f.contentY = Math.max(0, Math.min(1, (y - thumb.height / 2) / (height - thumb.height))) * (f.contentHeight - f.height) }
        onPressed: e => go(e.y)
        onPositionChanged: e => { if (pressed) go(e.y) }
        Rectangle {
            id: thumb
            anchors.right: parent.right
            y: f.visibleArea.yPosition / Math.max(0.0001, 1 - f.visibleArea.heightRatio) * (parent.height - height)
            width: bar.containsMouse || bar.pressed ? 6 : 4; radius: width / 2
            height: Math.max(24, f.visibleArea.heightRatio * f.height)
            color: Theme.scrollThumb
        }
    }
}
