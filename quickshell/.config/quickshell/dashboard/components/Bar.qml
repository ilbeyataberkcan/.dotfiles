import QtQuick
import qs

Rectangle {
    id: bar
    property real fraction
    property bool warn
    implicitHeight: 6
    radius: Theme.radiusBar
    color: Theme.inset
    Rectangle {
        width: Math.max(0, Math.min(1, bar.fraction)) * parent.width
        height: parent.height
        radius: parent.radius
        color: bar.warn ? Theme.warning : Theme.accent
    }
}
