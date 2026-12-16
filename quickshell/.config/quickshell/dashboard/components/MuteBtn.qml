import QtQuick
import qs

Btn {
    property bool muted
    property string label
    implicitWidth: 26
    implicitHeight: 26
    pad: 0
    iconName: muted ? "muted" : "volume"
    iconSize: 15
    fg: muted ? Theme.warning : lit ? Theme.text : Theme.textSecondary
    Accessible.name: (muted ? "Unmute " : "Mute ") + label
}
