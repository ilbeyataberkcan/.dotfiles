// Camera and microphone in use, and the phone camera: a click starts it, and once started opens its settings.
import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components
import qs.services
import "../services/cameras.js" as Cameras

Item {
    id: m
    implicitWidth: row.implicitWidth + 28
    readonly property bool starting: PhoneCam.busy || (PhoneCam.running && !PhoneCam.live)
    readonly property string phone: PhoneCam.live ? "Phone live · " + PhoneCam.describe(PhoneCam.settings)
        : PhoneCam.busy && PhoneCam.progress ? PhoneCam.progress
        : starting ? "Phone starting…" : PhoneCam.plugged ? "Phone ready · click to start" : PhoneCam.noDebug ? "USB debugging is off" : "Phone not plugged in"

    // One setting as a row of options: [{ text, value }]. Hidden when there is nothing to choose.
    component Choice: Column {
        id: ch
        property string label
        property var options: []    // [{ text, value }]
        property var current
        signal picked(var value)
        visible: options.length > 1
        width: parent.width
        spacing: 6
        SectionLabel { text: ch.label }
        Flow {
            width: parent.width
            spacing: 4
            Repeater {
                model: ch.options
                Btn {
                    required property var modelData
                    kind: modelData.value === ch.current ? "primary" : "inset"
                    implicitHeight: 26; pad: 10
                    size: 11; family: Theme.mono
                    text: modelData.text
                    Accessible.role: Accessible.RadioButton
                    Accessible.checked: modelData.value === ch.current
                    onClicked: ch.picked(modelData.value)
                }
            }
        }
    }

    Row {
        id: row
        x: 14
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10

        Btn {
            id: camBtn
            anchors.verticalCenter: parent.verticalCenter
            kind: PhoneCam.live ? "primary" : "filled"
            implicitWidth: 44; implicitHeight: 44; pad: 0
            iconName: "camera"; iconSize: 18
            Accessible.name: "Phone camera"
            tip: (PhoneCam.busy && PhoneCam.progress ? PhoneCam.progress + "\n" : PhoneCam.error ? PhoneCam.error + "\n" : "") + (PhoneCam.running || PhoneCam.live ? "Phone camera settings" : "Start the phone camera")
                + (PhoneCam.cameraUsers.length ? "\nCamera used by " + PhoneCam.cameraUsers.join(", ") : "")
            onClicked: PhoneCam.running || PhoneCam.live ? Pop.toggle(m, manage, { alignRight: true }) : PhoneCam.start()
            Rectangle { // in use by an app
                visible: PhoneCam.cameraUsers.length > 0
                x: parent.width - 11; y: 3
                width: 8; height: 8; radius: 4
                color: Theme.warning
            }
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: 132
            spacing: 2
            Row {
                spacing: 6
                Txt { text: "Camera"; size: 13; weight: Font.Medium }
                Spinner { visible: m.starting; anchors.verticalCenter: parent.verticalCenter }
            }
            Mono {
                width: parent.width
                size: Theme.micro
                // While starting, the step it waits on (tapping Allow on the phone) matters more than anything else.
                text: PhoneCam.busy ? m.phone : PhoneCam.error.split(". ")[0] || (PhoneCam.cameraUsers.length ? "Used by " + PhoneCam.cameraUsers.join(", ") : m.phone)
                color: PhoneCam.busy && PhoneCam.progress ? Theme.text : PhoneCam.error || PhoneCam.cameraUsers.length ? Theme.warning : Theme.textSecondary
            }
        }

        Rectangle {
            id: mic
            readonly property bool inUse: PhoneCam.micUsers.length > 0
            anchors.verticalCenter: parent.verticalCenter
            width: 44; height: 44; radius: Theme.radius
            color: inUse ? Theme.warningTint : Theme.inset
            Accessible.role: Accessible.Indicator
            Accessible.name: inUse ? "Microphone used by " + PhoneCam.micUsers.join(", ") : "Microphone not in use"
            Icon { anchors.centerIn: parent; name: "mic"; size: 18; color: mic.inUse ? Theme.warning : Theme.textSecondary }
            HoverHandler { onHoveredChanged: hovered ? Pop.hint(mic, mic.Accessible.name) : Pop.leave(mic) }
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: 110
            spacing: 2
            Txt { text: "Microphone"; size: 13; weight: Font.Medium }
            Mono {
                width: parent.width
                size: Theme.micro
                text: mic.inUse ? PhoneCam.micUsers.join(", ") : "Not in use"
                color: mic.inUse ? Theme.warning : Theme.textSecondary
            }
        }
    }

    Component {
        id: manage
        Column {
            id: p
            width: 340
            padding: 16
            spacing: 12
            readonly property real inner: width - 2 * padding
            property var d: Object.assign({}, PhoneCam.settings) // the draft; Apply saves it and restarts scrcpy
            readonly property var cams: PhoneCam.cameras
            readonly property var cam: cams.find(c => c.id === d.id) ?? cams[0] ?? null
            readonly property bool changed: JSON.stringify(d) !== JSON.stringify(PhoneCam.settings)
            function set(k, v) { const n = Object.assign({}, d); n[k] = v; d = n }
            function pickCamera(c) {
                const n = Object.assign({}, d, { id: c.id })
                if (!c.sizes.includes(n.size)) n.size = Cameras.sizes(c).find(s => s === "1920x1080") ?? Cameras.sizes(c)[0] ?? ""
                if (n.fps && !c.fps.includes(n.fps)) n.fps = 0
                if (!Cameras.zooms(c).includes(n.zoom)) n.zoom = 1
                if (c.facing !== "back") n.torch = false
                d = n
            }
            Component.onCompleted: PhoneCam.list()

            RowLayout {
                width: p.inner
                spacing: 10
                Column {
                    Layout.fillWidth: true
                    spacing: 2
                    Txt { text: "Phone camera"; size: Theme.titleSize; weight: Font.DemiBold }
                    Mono {
                        width: parent.width
                        text: PhoneCam.error || (PhoneCam.live ? `Live · ${PhoneCam.describe(PhoneCam.settings)} · ${PhoneCam.device}` : "Starting…")
                        color: PhoneCam.error ? Theme.warning : Theme.textSecondary
                    }
                }
                Btn { visible: PhoneCam.running; enabled: !PhoneCam.busy; implicitHeight: 30; pad: 12; text: "Stop"; onClicked: { PhoneCam.stop(); Pop.close() } }
            }
            Txt {
                width: p.inner
                wrapMode: Text.Wrap; elide: Text.ElideNone
                size: Theme.bodySmall; color: Theme.textSecondary
                text: !PhoneCam.running ? "Started outside the dashboard (scrcpy in a terminal). Stop it there to change its settings here."
                    : PhoneCam.cameraUsers.length ? "Used by " + PhoneCam.cameraUsers.join(", ") : "No app is using a camera yet."
            }

            Row {
                visible: !p.cam
                spacing: 8
                Spinner { visible: PhoneCam.listing; anchors.verticalCenter: parent.verticalCenter }
                Txt { text: PhoneCam.listing ? "Asking the phone for its cameras…" : "Couldn't read the phone's cameras."; size: Theme.bodySmall; color: Theme.textSecondary }
            }

            Column {
                visible: !!p.cam && PhoneCam.running
                width: p.inner
                spacing: 12

                Choice {
                    label: "Camera"
                    options: p.cams.map(c => ({ text: Cameras.cameraLabel(p.cams, c), value: c.id }))
                    current: p.cam?.id
                    onPicked: v => p.pickCamera(p.cams.find(c => c.id === v))
                }
                Choice {
                    label: "Resolution"
                    options: p.cam ? Cameras.sizes(p.cam).map(s => ({ text: Cameras.sizeLabel(s), value: s })) : []
                    current: p.d.size
                    onPicked: v => p.set("size", v)
                }
                Choice {
                    label: "Frame rate"
                    options: (p.cam?.fps ?? []).filter(f => f >= 15).map(f => ({ text: f + " fps", value: f }))
                    current: p.d.fps || 30
                    onPicked: v => p.set("fps", v === 30 ? 0 : v)
                }
                Choice {
                    label: "Zoom"
                    options: p.cam ? Cameras.zooms(p.cam).map(z => ({ text: z + "×", value: z })) : []
                    current: p.d.zoom
                    onPicked: v => p.set("zoom", v)
                }
                Choice {
                    label: "Rotation"
                    options: [0, 90, 180, 270].map(r => ({ text: r + "°", value: r }))
                    current: p.d.rotation
                    onPicked: v => p.set("rotation", v)
                }
                Choice {
                    label: "Bit rate"
                    options: [4, 8, 16, 24].map(b => ({ text: b + " Mbps", value: b }))
                    current: p.d.bitrate
                    onPicked: v => p.set("bitrate", v)
                }
                RowLayout {
                    width: parent.width
                    spacing: 8
                    Txt { text: "Mirror"; size: Theme.bodySmall }
                    Toggle { on: p.d.mirror; label: "Mirror"; onClicked: p.set("mirror", !p.d.mirror) }
                    Item { Layout.fillWidth: true }
                    Txt { visible: p.cam?.facing === "back"; text: "Torch"; size: Theme.bodySmall }
                    Toggle { visible: p.cam?.facing === "back"; on: p.d.torch; label: "Torch"; onClicked: p.set("torch", !p.d.torch) }
                }
                RowLayout {
                    width: parent.width
                    spacing: 10
                    Btn { kind: "primary"; enabled: p.changed && !PhoneCam.busy; implicitHeight: 30; pad: 12; text: "Apply"; weight: Font.DemiBold; onClicked: PhoneCam.apply(p.d) }
                    Txt { Layout.fillWidth: true; wrapMode: Text.Wrap; elide: Text.ElideNone; size: Theme.micro + 1; color: Theme.textSecondary; text: "Restarts the stream; an app may need to reselect the camera." }
                }
            }
        }
    }
}
