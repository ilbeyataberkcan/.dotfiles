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
    property alias audioRules: data.audioRules
    property alias fallbackSink: data.fallbackSink
    property alias lastTrack: data.lastTrack
    property alias clipTimes: data.clipTimes
    property alias phoneCamera: data.phoneCamera
    property alias phoneCameras: data.phoneCameras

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
            property var audioRules: []    // { app, input, target }: Audio.qml
            property string fallbackSink: "Main Audio" // where apps without a rule play
            property var lastTrack: null   // { title, artist, art, url }
            property var clipTimes: ({})   // cliphist id -> when it was copied (cliphist keeps no times)
            // scrcpy camera settings (PhoneCam.qml); id "" is the phone's first camera, fps 0 its default (30)
            property var phoneCamera: ({ id: "", size: "1920x1080", fps: 0, zoom: 1, rotation: 0, mirror: false, torch: false, bitrate: 8 })
            property var phoneCameras: []  // what the phone last reported, so the settings show before it answers
        }
    }
}
