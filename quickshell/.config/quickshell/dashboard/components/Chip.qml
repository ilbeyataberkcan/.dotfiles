import QtQuick
import qs

Rectangle {
    property alias text: label.text
    property bool accent
    implicitWidth: label.implicitWidth + 12
    implicitHeight: 16
    radius: Theme.radius
    color: accent ? Theme.accentChip : Theme.inset
    Mono { id: label; anchors.centerIn: parent; size: Theme.chip; color: parent.accent ? Theme.text : Theme.textSecondary; font.letterSpacing: 0.54 }
}
