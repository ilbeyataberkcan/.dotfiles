// Media players, most recently focused first, and Spotify's last track when it isn't running.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Mpris

Singleton {
    id: media
    readonly property var players: Mpris.players.values.filter(p => !p.dbusName.endsWith(".playerctld")) // playerctld mirrors another player
    property var cards: []   // order is fixed while the dashboard is open
    property var recent: []  // app ids, most recent first

    function touch(app) { if (app) recent = [app, ...recent.filter(a => a !== app)].slice(0, 30) }
    function matches(p, app) { return Apps.same(p.desktopEntry, app) || Apps.same(p.identity, app) }
    function rank(p) { const i = recent.findIndex(a => matches(p, a)); return i < 0 ? 99 : i }
    function sort() { cards = [...players].sort((a, b) => rank(a) - rank(b)) }

    onPlayersChanged: cards = cards.filter(p => players.includes(p)).concat(players.filter(p => !cards.includes(p)))
    Connections { target: Dash; function onOpenChanged() { if (Dash.open) media.sort() } }
    Connections { target: Hyprland; function onActiveToplevelChanged() { media.touch(Hyprland.activeToplevel?.wayland?.appId) } }

    function app(p) { // "Zen · YouTube" for a browser tab
        const host = String(p.metadata["xesam:url"] ?? "").match(/^https?:\/\/(?:www\.|m\.|music\.|open\.)?([^\/:]+)/)?.[1]
        const site = host?.split(".").slice(-2)[0]
        const own = Apps.label(p.desktopEntry || p.identity).replace(/ Browser$/, "")
        return site && !Apps.same(site, own) ? `${own} · ${site === "youtube" ? "YouTube" : site[0].toUpperCase() + site.slice(1)}` : own
    }
    function stream(p) { return Audio.playing.find(s => matches(p, Audio.appName(s)) || matches(p, s.properties["application.process.binary"])) ?? null }

    // --- playing state and Spotify memory ---
    readonly property MprisPlayer spotify: players.find(p => Apps.same(p.identity, "spotify")) ?? null
    readonly property bool ghost: !spotify && !!Store.lastTrack
    property string resumeState // "" | starting | failed

    property var decks: ({}) // dbusName -> Deck
    Instantiator { model: media.players; Deck {} }

    // Length and position of one player. Quickshell's own position ignores playback speed, and YouTube withdraws a
    // video's length, position and speed after every jump until it is paused and played again. So remember them.
    component Deck: Scope {
        id: d
        required property var modelData
        readonly property var p: modelData
        readonly property bool playing: p.isPlaying
        readonly property string track: p.trackTitle + "\n" + (p.metadata["xesam:url"] ?? "")
        readonly property real reported: p.lengthSupported ? p.length : 0 // 0: withdrawn, or a stream without an end
        readonly property real length: reported || (heldTrack === track ? held : 0)
        property real position // refreshed every second while the dashboard is open

        property string heldTrack
        property real held
        function hold() { if (reported > 0) { heldTrack = track; held = reported } }

        // The clock: `base` at time `at`, moving at `rate` while `running`.
        property real base
        property double at
        property bool running
        property real rate: 1
        property real seen    // p.position and when it was read: it counts plain seconds, so anything else is a jump
        property double seenAt
        function clock() { return base + (running ? (Date.now() - at) / 1000 * rate : 0) }
        function set(s) {
            base = s
            at = seenAt = Date.now()
            running = playing
            seen = p.position
            position = s
        }
        function tick() {
            const now = Date.now(), jump = Math.abs(p.position - seen - (running ? (now - seenAt) / 1000 : 0)) > 0.3
            seen = p.position
            seenAt = now
            if (jump && (p.position > 0 || reported > 0)) set(p.position)
            else position = clock()
        }
        // A position rather than Mpris' relative Seek, which Firefox browsers turn into a fixed 5 s.
        function seek(s) {
            const to = Math.max(0, Math.min(length, s))
            p.position = to
            set(to)
        }

        readonly property real speed: playing && reported > 0 ? p.rate : 0
        onSpeedChanged: if (speed > 0) { const s = clock(); rate = speed; set(s) }
        onPlayingChanged: {
            if (playing) media.touch(p.desktopEntry || p.identity)
            set(clock())
            settle.restart()
        }
        onReportedChanged: hold() // at once: after a jump YouTube reports it for a few ms only
        onTrackChanged: changed.restart()
        Component.onCompleted: { hold(); set(p.position); media.decks = Object.assign({}, media.decks, { [p.dbusName]: d }) }
        Component.onDestruction: { const all = Object.assign({}, media.decks); if (all[p?.dbusName] === d) { delete all[p.dbusName]; media.decks = all } }

        Connections { target: d.p; function onPositionChanged() { d.tick() } }
        Connections { target: Dash; function onOpenChanged() { if (Dash.open) { d.tick(); ask.running = true } } }
        Timer { interval: 1000; repeat: true; running: Dash.open && d.playing; onTriggered: d.tick() }
        Timer { id: changed; interval: 0; onTriggered: { d.hold(); d.set(d.p.position) } } // title, length and position arrive separately
        Timer { id: settle; interval: 300; onTriggered: ask.running = true }
        Process { // the player's actual position, which Quickshell reads only once
            id: ask
            command: ["busctl", "--user", "get-property", d.p.dbusName, "/org/mpris/MediaPlayer2", "org.mpris.MediaPlayer2.Player", "Position"]
            stdout: StdioCollector { onStreamFinished: { const s = parseInt(text.split(" ")[1]) / 1e6; if (s > 0 && d.reported > 0) d.set(s) } }
        }
    }
    Connections {
        target: media.spotify
        function onTrackTitleChanged() { remember.restart() }
        function onTrackArtUrlChanged() { remember.restart() }
    }
    onSpotifyChanged: if (spotify) remember.restart()
    Timer {
        id: remember // the fields of one track arrive separately
        interval: 800
        onTriggered: {
            const p = media.spotify
            if (p?.trackTitle) Store.lastTrack = { title: p.trackTitle, artist: p.trackArtist, album: p.trackAlbum, art: p.trackArtUrl, url: String(p.metadata["xesam:url"] ?? "") }
        }
    }

    // Starts Spotify in the scratchpad (Super+S) and plays the remembered track once it answers.
    property var wanted: null
    property int waited: 0
    function resume() {
        wanted = Store.lastTrack
        waited = 0
        resumeState = "starting"
        Hyprland.dispatch(`hl.dsp.exec_cmd("spotify-launcher", { workspace = "special:magic silent" })`)
        resumer.start()
    }
    Timer {
        id: resumer
        interval: 1000
        repeat: true
        onTriggered: {
            const p = media.spotify
            if (p?.isPlaying) { stop(); media.resumeState = ""; return }
            if (++media.waited > 40) { stop(); media.resumeState = "failed"; return }
            if (!p) return
            if (p.trackTitle && p.canPlay) p.play()
            else if (media.waited % 5 === 0) { // Spotify came up empty: ask for the track itself
                const id = media.wanted?.url.match(/track\/(\w+)/)?.[1]
                if (id) p.openUri("spotify:track:" + id)
            }
        }
    }
}
