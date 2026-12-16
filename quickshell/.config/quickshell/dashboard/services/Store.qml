// The few settings that outlive a restart (~/.local/state/quickshell/...).
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    property alias dnd: data.dnd
    property alias bluetoothAtBoot: data.bluetoothAtBoot
    property alias bluetoothBootId: data.bluetoothBootId
    property alias lastSink: data.lastSink
    property alias lastTrack: data.lastTrack
    property alias clipTimes: data.clipTimes

    FileView {
        id: file
        path: Quickshell.statePath("dashboard.json")
        blockLoading: true
        printErrors: false // absent on first run
        onAdapterUpdated: writeAdapter()
        JsonAdapter {
            id: data
            property bool dnd: false
            property bool bluetoothAtBoot: false
            property string bluetoothBootId
            property string lastSink       // last hardware output that was the default
            property var lastTrack: null   // { title, artist, art, url }
            property var clipTimes: ({})   // cliphist id -> when it was copied (cliphist keeps no times)
        }
    }
}
