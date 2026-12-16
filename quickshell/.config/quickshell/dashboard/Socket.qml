// A named slot: draws the tile and loads whatever module Dashboard.qml assigns to it.
import QtQuick
import qs.components
import qs.modules as Modules // unused here: makes Quickshell watch modules/ and reload when one is edited

Item {
    id: socket
    property string file
    property bool secondary // utility strips: darker, and their modules set their own horizontal padding
    readonly property alias module: loader.item
    readonly property bool available: loader.item?.available ?? true
    visible: available
    implicitWidth: (loader.item?.implicitWidth ?? 0) + (secondary ? 0 : 2 * Theme.tilePad)
    implicitHeight: (loader.item?.implicitHeight ?? 0) + (secondary ? 0 : 2 * Theme.tilePad)

    Shadow { anchors.fill: tile; spec: socket.secondary ? Theme.shadowSecondary : Theme.shadowTile }
    Rectangle { id: tile; anchors.fill: parent; radius: Theme.radiusLarge; color: socket.secondary ? Theme.tileSecondary : Theme.surface }
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons } // clicks on a tile never reach the scrim
    Loader { id: loader; anchors { fill: parent; margins: socket.secondary ? 0 : Theme.tilePad } source: "modules/" + socket.file }
}
