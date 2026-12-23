// Pipewire devices and app streams, routing, and the rules behind "why can't I hear it".
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import "audiorules.js" as Rules

Singleton {
    id: audio
    // What the virtual devices of this setup are for (pipewire.conf.d); others just say "virtual device".
    readonly property var notes: ({ "Main Audio": "feeds Carla", "Multimedia Audio": "feeds Carla", "Voice Chat Audio": "feeds Carla", "Master_Mix": "Carla's output", "Microphone FX": "end of FX chain" })

    readonly property var all: Pipewire.nodes.values.filter(n => n.audio)
    PwObjectTracker { objects: audio.all } // volume, mute and properties are only live on tracked nodes

    function isVirtual(n) { return !!n && !n.isStream && !n.properties["device.api"] }
    function isDuplex(n) { return n.type === PwNodeType.AudioDuplex }
    // A duplex node is listed as an input only: as an output it would feed apps into a microphone.
    readonly property var sinks: all.filter(n => !n.isStream && n.isSink && !isDuplex(n)).sort(byRealFirst)
    readonly property var sources: all.filter(n => !n.isStream && (!n.isSink || isDuplex(n))).sort(byRealFirst)
    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    function byRealFirst(a, b) { return isVirtual(a) - isVirtual(b) || a.id - b.id }

    // Loopbacks and filters (link-group) and level meters (monitors) are plumbing, not apps.
    readonly property var streams: all.filter(n => n.isStream && !n.properties["node.link-group"] && n.properties["stream.monitor"] !== "true" && n.properties["application.name"] !== "Quickshell Peak Detect")
    readonly property var playing: streams.filter(n => n.isSink)
    readonly property var recording: streams.filter(n => !n.isSink)

    function name(n) { return !n ? "Not connected" : isVirtual(n) ? (n.description || n.name).replace(/ \(.*\)$/, "") : (n.nickname || n.description || n.name) }
    function port(n) { return isVirtual(n) ? (notes[n.name] ?? "virtual device") : (n.properties["device.profile.description"] ?? "") }
    function appName(n) { return n.properties["application.name"] || n.properties["application.process.binary"] || n.description || n.name }

    // The device a stream is linked to.
    function deviceOf(n) {
        const groups = Pipewire.linkGroups.values
        if (n.isSink) return groups.find(g => g.source === n && g.target && !g.target.isStream)?.target ?? null
        return groups.find(g => g.target === n && g.source)?.source ?? null
    }
    // Does anything but a level meter take this virtual device's sound?
    function goesNowhere(n) { return isVirtual(n) && !Pipewire.linkGroups.values.some(g => g.source === n && g.target?.name !== "quickshell") }

    // Same as pavucontrol: WirePlumber moves the stream to its target.object and remembers it per app. The target must
    // be the device's object.serial as Spa:Id: WirePlumber links a name too, but only stores a serial for the next start.
    function route(stream, device) { if (device) Quickshell.execDetached(["pw-metadata", String(stream.id), "target.object", String(device.properties["object.serial"]), "Spa:Id"]) }

    // Routing rules (Store.audioRules, matched by audiorules.js) send streams to a device whatever the default is. They
    // know no particular app: a stream is an app (its names) playing something (its media.name, and the page URL when the
    // app's media player reports one), and a rule names an app and optionally a part of it. The narrowest rule wins;
    // outputs with no rule and no device of their own go to Store.fallbackSink ("" = follow the default output).
    property var pages: ({}) // stream id -> page URL. Remembered, since a browser's player only reports its latest tab.
    function ids(n) { const p = n.properties; return [p["application.name"], p["application.process.binary"], p["application.icon-name"]].filter(s => s) }
    function title(n) { return n.properties["media.name"] ?? "" }
    function pageOf(n) {
        const t = title(n), p = Media.players.find(p => p.trackTitle && t.includes(p.trackTitle) && ids(n).some(a => Media.matches(p, a)))
        return String(p?.metadata["xesam:url"] ?? "")
    }
    // What decides where a stream goes: { rule, target }, rule null for the fallback, or null when nothing does.
    function decide(n, name, url) {
        if (!n.ready || !streams.includes(n)) return null // loopbacks and filters are plumbing: routing Master Mix's loopback into a sink would loop
        const rule = Rules.find(Store.audioRules, { input: !n.isSink, names: ids(n), name, url }, Apps.same), p = n.properties
        if (rule) return { rule, target: rule.target }
        return n.isSink && Store.fallbackSink && !p["target.object"] && !p["node.target"] ? { rule: null, target: Store.fallbackSink } : null
    }
    function byName(name) { return all.find(d => !d.isStream && d.name === name) ?? null }
    function setRule(rule) { Store.audioRules = Rules.put(Store.audioRules, rule) }
    function removeRule(rule) { Store.audioRules = Rules.drop(Store.audioRules, rule) }
    // Open streams this rule (null: the fallback) decides that are somewhere else, and moving them there. Editing a rule
    // leaves open streams alone, so this is up to the user.
    function strays(rule) {
        return streams.filter(n => {
            const d = decide(n, title(n), pages[n.id] ?? "")
            return d && (rule ? d.rule && Rules.same(d.rule, rule) : !d.rule) && deviceOf(n)?.name !== d.target
        })
    }
    function gather(rule) { for (const n of strays(rule)) route(n, byName(rule ? rule.target : Store.fallbackSink)) }

    // Routes a stream when it appears, and again only when what it plays changes which rule decides it. Between those,
    // a device picked by hand stays.
    Instantiator {
        model: ScriptModel { values: audio.streams } // keeps each stream's watcher while others come and go
        delegate: QtObject {
            id: w
            required property PwNode modelData
            readonly property string name: modelData.ready ? audio.title(modelData) : ""
            readonly property string found: modelData.ready ? audio.pageOf(modelData) : ""
            readonly property bool ready: modelData.ready
            property string page
            property int nodeId // modelData is gone by onDestruction
            property var last: null // what it played at the last decision
            function check() {
                if (!ready) return
                if (found && found !== page) { page = found; audio.pages = Object.assign({}, audio.pages, { [modelData.id]: found }) }
                const before = last && audio.decide(modelData, last.name, last.url), now = audio.decide(modelData, name, page)
                if (now && (!last || before?.target !== now.target)) {
                    const d = audio.byName(now.target)
                    if (d !== audio.deviceOf(modelData)) audio.route(modelData, d)
                }
                last = { name, url: page }
            }
            onReadyChanged: Qt.callLater(check)
            onNameChanged: Qt.callLater(check)
            onFoundChanged: Qt.callLater(check)
            Component.onCompleted: { nodeId = modelData.id; Qt.callLater(check) }
            Component.onDestruction: { const left = Object.assign({}, audio.pages); delete left[nodeId]; audio.pages = left }
        }
    }
    function setVolume(n, v) { if (n?.audio) n.audio.volume = v }
    function toggleMute(n) { if (n?.audio) n.audio.muted = !n.audio.muted }
    function makeDefault(n) {
        if (n.isSink && !isDuplex(n)) { if (!isVirtual(n)) Pipewire.preferredDefaultAudioSink = n }
        else Pipewire.preferredDefaultAudioSource = n
    }

    function silent(n) { return !n?.audio || n.audio.muted || n.audio.volume < 0.005 }

    // First matching reason an app can't be heard, or null.
    function issue(n) {
        if (!n?.audio) return null
        if (n.audio.muted) return { warn: true, text: n.isSink ? "Playing, but muted here." : "Recording, but muted here.", fix: "Unmute", run: () => { n.audio.muted = false } }
        if (n.audio.volume < 0.005) return { warn: true, text: `${n.isSink ? "Playing" : "Recording"}, but its own volume is 0%.`, fix: "Set to 100%", run: () => { n.audio.volume = 1 } }
        const d = deviceOf(n), fallback = n.isSink ? sink : source
        const reroute = fallback && fallback !== d && !(n.isSink && isVirtual(fallback)) ? { fix: "Send to " + name(fallback), run: () => route(n, fallback) } : {}
        if (!d) return Object.assign({ warn: true, text: n.isSink ? "Not connected to any output." : "Not connected to any input." }, reroute)
        if (n.isSink && goesNowhere(d)) return Object.assign({ warn: true, text: `Sent to ${name(d)}, which goes nowhere: ${/Carla/.test(notes[d.name]) ? "Carla isn't running" : "nothing is listening to it"}.` }, reroute)
        if (silent(d)) return { warn: true, text: `${n.isSink ? "Playing to" : "Recording from"} ${name(d)}, which is ${d.audio?.muted ? "muted" : "at 0%"}.`, fix: d.audio?.muted ? "Unmute device" : "Set to 64%",
            run: () => { d.audio.muted = false; if (d.audio.volume < 0.005) d.audio.volume = 0.64 } }
        return null
    }

    // A virtual sink must not stay the chosen default output: it would play to nobody. Only an explicit choice is
    // undone. A temporary fallback (USB headset not up yet at login) is left for WirePlumber to settle.
    readonly property PwNode chosen: Pipewire.preferredDefaultAudioSink
    onChosenChanged: guard()
    onSinksChanged: guard()
    function guard() {
        if (!chosen?.ready) return
        if (!isVirtual(chosen)) { if (Store.lastSink !== chosen.name) Store.lastSink = chosen.name; return }
        const last = sinks.find(n => n.name === Store.lastSink)
        if (last) Pipewire.preferredDefaultAudioSink = last
    }
}
