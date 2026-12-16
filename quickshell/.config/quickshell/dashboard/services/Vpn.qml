// Private Internet Access, through piactl and the files its client keeps.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: vpn
    property bool installed: false
    property string state: "Disconnected"
    property string region: "auto"
    property var regions: [] // { id, name, ms }, fastest first
    property var recent: []  // ids
    readonly property bool on: state === "Connected"
    readonly property bool busy: !["Connected", "Disconnected"].includes(state) || starting
    property bool starting: false
    readonly property var active: regions.find(r => r.id === region) ?? { id: "auto", name: "Automatic", ms: 0 }

    function slug(name) { return name.toLowerCase().replace(/[^a-z0-9]+/g, "-").replace(/^-|-$/g, "") }
    // The current region, then recent ones, then the fastest.
    function shortlist(query) {
        const all = [{ id: "auto", name: "Automatic", ms: 0 }, ...regions]
        if (query) return all.filter(r => r.name.toLowerCase().includes(query.toLowerCase())).slice(0, 5)
        const picked = [active, ...recent.map(id => regions.find(r => r.id === id)), ...all].filter(r => r)
        return picked.filter((r, i) => picked.findIndex(p => p.id === r.id) === i).slice(0, 5)
    }
    function connect() {
        starting = true
        // piactl only connects while PIA's own client runs.
        act.exec(["sh", "-c", `pgrep -f /opt/piavpn/bin/pia-client >/dev/null || { setsid /opt/piavpn/bin/pia-client --quiet >/dev/null 2>&1 & sleep 4; }; piactl connect`])
    }
    function disconnect() { act.exec(["piactl", "disconnect"]) }
    function pick(id) { region = id; act.exec(["piactl", "set", "region", id]) }

    Process { id: act; onExited: { vpn.starting = false; getRegion.running = true } }
    Process { running: true; command: ["sh", "-c", "command -v piactl"]; onExited: code => vpn.installed = code === 0 }
    Process { running: vpn.installed && Dash.open; command: ["piactl", "monitor", "connectionstate"]; stdout: SplitParser { onRead: line => vpn.state = line.trim() } }
    Process { id: getRegion; command: ["piactl", "get", "region"]; stdout: StdioCollector { onStreamFinished: if (text.trim()) vpn.region = text.trim() } }
    Connections { target: Dash; function onOpenChanged() { if (Dash.open && vpn.installed) { getRegion.running = true; data.reload(); client.reload() } } }

    FileView {
        id: data
        path: "/opt/piavpn/etc/data.json"
        printErrors: false
        onLoaded: {
            const d = JSON.parse(text())
            vpn.regions = d.cachedModernRegionsList.regions.filter(r => !r.offline).map(r => ({ id: vpn.slug(r.name), key: r.id, name: r.name, ms: d.modernLatencies[r.id] ?? 0 })).sort((a, b) => (a.ms || 9999) - (b.ms || 9999))
            client.reload()
        }
    }
    FileView {
        id: client
        path: Quickshell.env("HOME") + "/.config/privateinternetaccess/clientsettings.json"
        printErrors: false
        onLoaded: vpn.recent = (JSON.parse(text()).recentLocations ?? []).map(k => vpn.regions.find(r => r.key === k)?.id).filter(id => id)
    }
}
