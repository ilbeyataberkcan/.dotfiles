import QtQuick
import qs

Rectangle { // 40 px icon well of the connection tabs
    property alias icon: i.name
    property bool lit: true
    implicitWidth: 40
    implicitHeight: 40
    radius: Theme.radiusLarge
    color: Theme.inset
    Icon { id: i; anchors.centerIn: parent; size: 18; color: parent.lit ? Theme.text : Theme.textSecondary }
}
