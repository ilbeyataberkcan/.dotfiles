// Pipewire devices and app streams, routing, and the rules behind "why can't I hear it".
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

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

    // Routing rules (Store.audioRules: { app, keys?, input, target }) keep every app on its own device whatever the default
    // is. A stream matches when any of its names is Apps.same as a rule key: `keys` come from the app's desktop entry
    // (id, name, window class, command), so "Zen Browser" also catches the stream "Zen" of "zen-bin". Outputs with no
    // rule and no device of their own go to Store.fallbackSink ("" = follow the default output).
    function ids(n) { const p = n.properties; return [p["application.name"], p["application.process.binary"], p["application.icon-name"]].filter(s => s) }
    function ruleFor(n) {
        const k = ids(n)
        return Store.audioRules.find(r => r.input === !n.isSink && (r.keys ?? [r.app]).some(a => k.some(b => Apps.same(a, b)))) ?? null
    }
    function wanted(n) {
        if (!n.ready || !streams.includes(n)) return "" // loopbacks and filters are plumbing: routing Master Mix's loopback into a sink would loop
        const r = ruleFor(n), p = n.properties
        return r ? r.target : n.isSink && !p["target.object"] && !p["node.target"] ? Store.fallbackSink : ""
    }
    function byName(name) { return all.find(d => !d.isStream && d.name === name) ?? null }
    // Rules are JSON copies, so they are told apart by app + direction, never by object identity.
    function setRule(app, input, target, keys) {
        app = app.trim()
        const old = Store.audioRules.find(r => r.input === input && r.app.toLowerCase() === app.toLowerCase())
        keys = keys ?? old?.keys
        if (app) Store.audioRules = Store.audioRules.filter(r => r !== old).concat([keys ? { app, keys, input, target } : { app, input, target }])
    }
    function removeRule(index) { Store.audioRules = Store.audioRules.filter((r, i) => i !== index) }
    // Picking a device for an app is remembered as its rule, so the next start goes there too.
    function routeApp(stream, device) {
        const app = stream.properties["application.name"] || stream.properties["application.process.binary"]
        if (app) setRule(app, !stream.isSink, device.name)
        route(stream, device)
    }
    Instantiator {
        model: audio.streams
        delegate: QtObject {
            required property PwNode modelData
            readonly property string want: audio.wanted(modelData)
            function go() { const d = audio.byName(want); if (d && d !== audio.deviceOf(modelData)) audio.route(modelData, d) }
            onWantChanged: go()
            Component.onCompleted: go()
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
