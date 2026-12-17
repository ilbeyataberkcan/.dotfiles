// The phone as a webcam (scrcpy into the "Phone Camera" loopback, see phone-camera.sh), and which apps are
// using a camera or the microphone right now.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import "cameras.js" as Cameras

Singleton {
    id: cam
    readonly property string script: Quickshell.shellPath("services/phone-camera.sh")

    property string unit: "inactive"  // systemd state of the scrcpy unit
    property string device            // /dev/videoN of the loopback, "" until it is set up
    property bool writing: false      // a scrcpy has the loopback open: frames are flowing
    property var openers: []          // apps other than scrcpy with a camera device open
    property bool busy: false         // a start, stop or restart is running
    property string progress          // the start's latest step ("Unlock the phone and tap Allow…")
    property var phones: []           // serials of plugged-in phones with USB debugging on
    readonly property bool plugged: phones.length > 0
    property bool noDebug: false      // a phone is plugged in with USB debugging off
    onPluggedChanged: error = ""      // a new plug-in deserves a fresh try
    property bool listing: false
    property string error
    property real since: 0            // when we started the unit (epoch s), to find its last error
    property bool expected: false     // we started it and nobody stopped it

    readonly property bool running: unit === "active" || unit === "activating" // started from here
    readonly property bool live: writing
    readonly property var settings: Store.phoneCamera
    readonly property var cameras: Store.phoneCameras

    // Apps on PipeWire's camera (portal) show as video streams; pipewire itself is what holds the device then.
    readonly property var videoStreams: Pipewire.nodes.values.filter(n => n.isStream && !n.audio)
    PwObjectTracker { objects: cam.videoStreams }
    readonly property var cameraUsers: unique([
        ...openers.filter(c => c !== "pipewire" && c !== "wireplumber").map(c => Apps.label(c.replace(/-bin$/, ""))),
        ...videoStreams.filter(n => n.properties["media.class"] === "Stream/Input/Video").map(n => Apps.label(Audio.appName(n)))
    ])
    readonly property var micUsers: unique(Audio.recording.map(n => Apps.label(Audio.appName(n))))
    function unique(list) { return list.filter((x, i) => x && list.indexOf(x) === i) }

    function start() {
        if (busy) return
        error = ""
        run(["start", ...Cameras.args(settings)])
    }
    function apply(s) {
        Store.phoneCamera = s
        error = ""
        run(["restart", ...Cameras.args(s)])
    }
    function stop() { expected = false; run(["stop"]) }
    function run(args) {
        busy = true
        progress = ""
        if (args[0] !== "stop") { since = Math.floor(Date.now() / 1000); expected = true }
        act.command = [script, ...args]
        act.running = true
    }
    function list() {
        if (listing) return
        listing = true
        lister.running = true
    }

    function describe(s) {
        const fps = s.fps || 30
        return s.size ? `${Cameras.sizeLabel(s.size)} · ${fps} fps` : `${fps} fps`
    }

    Process {
        id: act
        stdout: SplitParser { onRead: line => { if (line.trim()) cam.progress = line.trim() } }
        onExited: code => {
            cam.busy = false
            if (code !== 0 && act.command[1] !== "stop") { cam.expected = false; cam.error = cam.progress || "Couldn't start scrcpy" }
            else if (act.command[1] !== "stop") cam.list() // learn this phone's cameras while it is plugged in
            probe.running = true
        }
    }
    Process {
        id: lister
        command: [cam.script, "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                const found = Cameras.parse(text)
                if (found.length) Store.phoneCameras = found
            }
        }
        onExited: cam.listing = false
    }
    // scrcpy exiting by itself (unplugged, unsupported size): say why.
    Process {
        id: why
        command: [cam.script, "why", String(cam.since)]
        stdout: StdioCollector { onStreamFinished: cam.error = text.trim().replace(/^.*?ERROR:\s*/, "") || "scrcpy stopped" }
    }

    Timer { interval: 2000; running: Dash.open; repeat: true; triggeredOnStart: true; onTriggered: probe.running = true }
    Process {
        id: probe
        command: [cam.script, "status"]
        stdout: StdioCollector {
            onStreamFinished: {
                const f = { state: "inactive", device: "" }, opens = [], usb = []
                for (const line of text.split("\n")) {
                    const i = line.indexOf("=")
                    if (i < 0) continue
                    const k = line.slice(0, i), v = line.slice(i + 1)
                    if (k === "open") opens.push(v.split(" ")); else if (k === "usb") usb.push(v); else if (k === "nodebug") f.nodebug = true; else f[k] = v
                }
                cam.unit = f.state || "inactive"
                if (usb.join() !== cam.phones.join()) cam.phones = usb
                cam.noDebug = !!f.nodebug
                cam.device = f.device
                cam.writing = !!f.device && opens.some(([dev, comm]) => dev === f.device && comm === "scrcpy")
                cam.openers = opens.filter(([dev, comm]) => comm !== "scrcpy").map(([dev, comm]) => comm)
                if (cam.expected && !cam.running && !cam.busy) { cam.expected = false; why.running = true }
            }
        }
    }
}
