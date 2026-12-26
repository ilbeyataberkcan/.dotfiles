// Live signal level of one Pipewire node. It only listens while `active`, and shows nothing it didn't measure.
import QtQuick
import qs
import Quickshell.Services.Pipewire

Rectangle {
    id: m
    property PwNode node
    property bool active
    property bool silent // muted or at 0%: audio may flow, but none of it is heard
    // Some apps (Spotify) don't label their channels, and pro-audio devices number them (AUX0…): Quickshell can't meter those.
    readonly property bool measurable: !!node?.audio && node.audio.channels.length > 0 && !node.audio.channels.some(c => c === PwAudioChannel.Unknown || c >= PwAudioChannel.AuxRangeStart)
    property real level: 0
    property int quietFor: 0 // ms without signal since listening started

    implicitHeight: 3
    opacity: measurable ? 1 : 0
    radius: Theme.radiusTrack
    color: Theme.inset
    onActiveChanged: { quietFor = 0; level = 0 }
    onNodeChanged: quietFor = 0
    onMeasurableChanged: { quietFor = 0; level = 0 }

    PwNodePeakMonitor { id: peak; node: m.node; enabled: m.active && m.measurable }
    Timer {
        interval: Theme.levelTick
        running: m.active && m.measurable
        repeat: true
        onTriggered: {
            const p = peak.peak || 0
            m.quietFor = p > 0.0005 ? 0 : m.quietFor + interval
            m.level = m.silent ? 0 : Math.min(1, Math.cbrt(p)) // same cubic curve as the volume scale
        }
    }
    Rectangle {
        width: m.level * parent.width
        height: parent.height
        radius: parent.radius
        color: Theme.level
        Behavior on width { NumberAnimation { duration: m.level === 0 ? Theme.decay : Theme.levelTick; easing.type: m.level === 0 ? Easing.OutQuad : Easing.Linear } }
    }
}
