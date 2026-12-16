// Wi-Fi through NetworkManager. Never scans continuously: three checks on open, or one scan on request.
// Passwords go to NetworkManager over D-Bus, never on a command line.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Networking

Singleton {
    id: wifi
    readonly property var device: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var wired: Networking.devices.values.find(d => d.type === DeviceType.Wired && d.connected) ?? null
    readonly property bool on: Networking.wifiEnabled
    readonly property bool online: Networking.connectivity === NetworkConnectivity.Full || Networking.connectivity === NetworkConnectivity.Unknown
    readonly property var networks: device?.networks.values ?? []
    readonly property var current: networks.find(n => n.connected) ?? null

    property var saved: []        // SSIDs, most recently used first, as of the last nmcli run
    // A network in range knows best: `saved` can still hold one that was just forgotten.
    readonly property var known: saved.filter(s => net(s)?.known ?? true)
    property var found: ({})      // SSID -> { strength, secured, enterprise }, seen since the last check started
    property int check: 0         // 1..3 while checking
    property bool checked: false
    property string scan: "idle"  // idle | scanning | done
    property string ip
    property string band

    readonly property var recent: {
        const c = current?.name
        return (c ? [c, ...known.filter(n => n !== c)] : known).slice(0, 4)
    }
// Built from `found`: Quickshell itself drops unknown networks once scanning stops.
    readonly property var others: Object.keys(found).filter(s => !known.includes(s) && s !== current?.name).sort((a, b) => found[b].strength - found[a].strength)

    function net(ssid) { return networks.find(n => n.name === ssid) ?? null }
    function secured(n) { return n && n.security !== WifiSecurityType.Open && n.security !== WifiSecurityType.Owe }
    function enterprise(n) { return n && [WifiSecurityType.Wpa2Eap, WifiSecurityType.WpaEap, WifiSecurityType.Wpa3SuiteB192].includes(n.security) }
    function setRadio(v) { Networking.wifiEnabled = v }

    Binding { target: Sys; property: "iface"; value: (wifi.current || !wifi.wired ? wifi.device?.name : wifi.wired.name) ?? "" }
    Binding { target: wifi.device; property: "scannerEnabled"; value: wifi.check > 0 || wifi.scan === "scanning" || wifi.asking !== "" || wifi.busy !== ""; when: wifi.device !== null }

    // --- connection quality: only while the Wi-Fi tab is on screen, and no further than the router ---
    property bool watched: false
    property int dbm: 0            // 0: unknown
    property int linkSpeed: 0      // Mb/s negotiated with the router
    property var pings: []         // last 10 router replies in ms, -1 when lost
    readonly property var replies: pings.filter(p => p >= 0).sort((a, b) => a - b)
    readonly property real ping: replies.length ? replies[Math.floor(replies.length / 2)] : -1 // median
    readonly property int loss: pings.length ? Math.round(100 * (1 - replies.length / pings.length)) : 0
    readonly property string signalWord: !dbm ? "–" : dbm >= -55 ? "Excellent" : dbm >= -67 ? "Good" : dbm >= -75 ? "Fair" : "Weak"
    readonly property bool measuring: Dash.open && watched && current !== null
    onMeasuringChanged: { pings = []; if (!measuring) dbm = linkSpeed = 0 }
    Process {
        running: wifi.measuring
        command: ["sh", "-c", `dev=$(busctl --system call org.freedesktop.NetworkManager /org/freedesktop/NetworkManager org.freedesktop.NetworkManager GetDeviceByIpIface s "$1" | cut -d'"' -f2)
            while :; do
                echo "dbm $(awk -v d="$1:" '$1 == d { print int($4) }' /proc/net/wireless)"
                echo "link $(busctl --system get-property org.freedesktop.NetworkManager "$dev" org.freedesktop.NetworkManager.Device.Wireless Bitrate | cut -d' ' -f2)"
                gw=$(ip -4 route show default dev "$1" | awk '{ print $3; exit }')
                [ -n "$gw" ] && echo "ping $(ping -n -c 1 -W 1 "$gw" | sed -n 's/.*time=\\([0-9.]*\\).*/\\1/p')"
                sleep 2
            done`, "quality", wifi.device?.name ?? ""]
        stdout: SplitParser {
            onRead: line => {
                const [k, v] = line.split(" ")
                if (k === "dbm") wifi.dbm = parseInt(v) || 0
                else if (k === "link") wifi.linkSpeed = Math.round((parseInt(v) || 0) / 1000)
                else if (k === "ping") wifi.pings = [...wifi.pings, v ? parseFloat(v) : -1].slice(-10)
            }
        }
    }

    // --- checks: at 0, 3 and 6 s ---
    function probe() { found = {}; checked = false; check = 1; look(); info.running = true }
    function look() {
        const f = Object.assign({}, found)
        for (const n of networks) if (n.name) f[n.name] = { strength: n.signalStrength, secured: secured(n), enterprise: enterprise(n) }
        found = f
    }
    onNetworksChanged: {
        if (check > 0 || scan === "scanning") look()
        if (busy && !started) begin()
    }
    Timer {
        interval: 3000; repeat: true
        running: wifi.check > 0
        onTriggered: { wifi.look(); if (wifi.check === 3) { wifi.check = 0; wifi.checked = true } else wifi.check++ }
    }
    Connections { target: Dash; function onOpenChanged() { if (Dash.open) { wifi.scan = "idle"; wifi.error = ""; wifi.asking = ""; if (wifi.on) wifi.probe() } else { wifi.check = 0; wifi.scan = "idle" } } }
    onOnChanged: if (on && Dash.open) probe()

    function scanOthers() { scan = "scanning"; scanTimer.restart() }
    Timer { id: scanTimer; interval: 5000; onTriggered: { wifi.look(); wifi.scan = "done" } }

    // --- connecting: one attempt at a time, and every way it can end goes through settle() ---
    property string busy     // SSID being connected
    property string asking   // SSID whose password form is open
    property string error    // shown in the form, or on the row
    property string errorFor
    property string previous // SSID to return to when the attempt fails
    property bool wasKnown: false
    property bool started: false
    property bool moving: false // NetworkManager has picked the attempt up
    property string secret
    readonly property var pending: busy ? net(busy) : null

    function connectTo(ssid, password) {
        if (ssid === busy || !found[ssid]) return
        if (busy) settle("", false)
        else previous = current?.name ?? ""
        error = ""
        if (found[ssid].secured && !known.includes(ssid) && !password) { asking = ssid; return }
        asking = password ? ssid : ""
        wasKnown = known.includes(ssid)
        started = false
        moving = false
        secret = password
        busy = ssid
        giveUp.restart()
        begin()
    }
    function begin() { // the network object may only appear once scanning is back on
        const n = net(busy)
        if (!n || started) return
        started = true
        const psk = secret
        secret = ""
        psk ? n.connectWithPsk(psk) : n.connect()
    }
    function settle(message, ask) {
        const n = pending, ssid = busy
        busy = ""
        secret = ""
        giveUp.stop()
        error = message
        errorFor = ssid
        asking = message && ask ? ssid : ""
        if (!wasKnown && n?.known && !n.connected) n.forget() // don't keep a profile that never worked
        info.running = true
    }
    function fail(message, ask) {
        const n = pending, back = net(previous)
        settle(message, ask)
        if (back && back !== n) { if (!back.connected) back.connect() }
        else if (n?.stateChanging) n.disconnect()
    }
    function cancel() { fail("", false) }
    function forget(ssid) {
        if (ssid === busy) cancel()
        net(ssid)?.forget()
    }
    Connections {
        target: wifi.pending
        ignoreUnknownSignals: true
        function onConnectedChanged() { if (wifi.pending?.connected) wifi.settle("", false) }
        function onKnownChanged() { if (wifi.started && wifi.wasKnown && !wifi.pending?.known) wifi.fail("", false) } // forgotten elsewhere
        function onStateChanged() { if (wifi.pending?.state === ConnectionState.Connecting) wifi.moving = true }
        function onConnectionFailed(reason) {
            const locked = wifi.secured(wifi.pending)
            if (reason === ConnectionFailReason.NoSecrets && locked) wifi.fail("Wrong password", true)
            else if (reason === ConnectionFailReason.WifiNetworkLost) wifi.fail("Network lost", false)
            else wifi.fail("Couldn't connect", locked && !wifi.wasKnown)
        }
    }
    // Stopped without a reason. The pause leaves time for connectionFailed, which says more.
    Timer { interval: 1500; running: wifi.moving && wifi.pending?.state === ConnectionState.Disconnected; onTriggered: wifi.fail("Couldn't connect", false) }
    Timer { id: giveUp; interval: 20000; onTriggered: wifi.fail("No answer", wifi.secured(wifi.pending) && !wifi.wasKnown) }

    onCurrentChanged: if (Dash.open) info.running = true
    Process { // known networks by last use, then address and band, which Quickshell doesn't expose
        id: info
        command: ["sh", "-c", `nmcli -t -e no -f UUID,TYPE,TIMESTAMP connection show | awk -F: '$2 == "802-11-wireless" { print $3, $1 }' | sort -rn | head -n 8 | while read -r _ u; do echo "ssid $(nmcli -e no -g 802-11-wireless.ssid connection show "$u")"; done
            echo "ip $(nmcli -e no -g IP4.ADDRESS device show "$1" | head -n1 | cut -d/ -f1)"
            echo "freq $(nmcli -t -e no -f IN-USE,FREQ device wifi list --rescan no ifname "$1" | sed -n 's/^\\*://p')"`, "info", wifi.device?.name ?? ""]
        stdout: StdioCollector {
            onStreamFinished: {
                const get = k => text.split("\n").filter(l => l.startsWith(k + " ")).map(l => l.slice(k.length + 1))
                wifi.saved = [...new Set(get("ssid").filter(s => s))]
                wifi.ip = get("ip")[0] ?? ""
                const mhz = parseInt(get("freq")[0])
                wifi.band = !mhz ? "" : mhz < 3000 ? "2.4 GHz" : mhz < 5925 ? "5 GHz" : "6 GHz"
            }
        }
    }
}
