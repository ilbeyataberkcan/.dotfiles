// Bluetooth through BlueZ. Like Wi-Fi it checks three times on open and never scans continuously.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io

Singleton {
    id: bt
    property bool service: false // bluetooth.service is running
    readonly property var adapter: service ? Bluetooth.defaultAdapter : null
    readonly property bool on: adapter?.enabled ?? false
    readonly property var devices: adapter?.devices.values ?? []
    readonly property var paired: devices.filter(d => d.paired || d.bonded).sort((a, b) => b.connected - a.connected).slice(0, 4)
    readonly property var nearby: devices.filter(d => !d.paired && !d.bonded && d.deviceName)
    readonly property int connected: devices.filter(d => d.connected).length
    property int check: 0
    property bool checked: false
    property var found: ({})
    property string scan: "idle"
    property string error

    function probe() { if (!on) return; found = {}; checked = false; check = 1 }
    function icon(d) {
        const i = d.icon
        return /head|audio/.test(i) ? "headphones" : /keyboard/.test(i) ? "keyboard" : /mouse|tablet/.test(i) ? "mouse" : /gaming/.test(i) ? "gamepad" : /phone/.test(i) ? "phone" : "bluetooth"
    }
    // shortcut: BlueZ doesn't say through Quickshell whether a paired device is in range, so "not found" only means it
    // didn't connect during the checks, and it stays clickable. Upgrade when Quickshell exposes RSSI.
    Timer { interval: 3000; repeat: true; running: bt.check > 0; onTriggered: if (bt.check === 3) { bt.check = 0; bt.checked = true } else bt.check++ }
    Binding { target: bt.adapter; property: "discovering"; value: bt.scan === "scanning"; when: bt.adapter !== null && bt.on }
    function scanNew() { error = ""; scan = "scanning"; stopScan.restart() }
    Timer { id: stopScan; interval: 20000; onTriggered: bt.scan = "done" }

    function pair(d) { error = ""; pairing = d; d.trusted = true; d.pair(); pairTimeout.restart() }
    property var pairing: null
    Timer { id: pairTimeout; interval: 30000; onTriggered: if (bt.pairing) { if (!bt.pairing.paired) bt.error = `Couldn't pair ${bt.pairing.name}. If it needs a PIN, pair it once with bluetoothctl.`; bt.pairing = null } }
    Connections { target: bt.pairing; ignoreUnknownSignals: true; function onPairedChanged() { if (bt.pairing?.paired) { bt.pairing.connect(); bt.pairing = null; bt.scan = "idle" } } }

    Connections { target: Dash; function onOpenChanged() { if (Dash.open) { probeService.running = true; bt.probe() } else { bt.check = 0; bt.scan = "idle" } } }
    Process { id: probeService; running: true; command: ["systemctl", "is-active", "--quiet", "bluetooth"]; onExited: code => bt.service = code === 0 }

    // The polkit password prompt opens behind the overlay, so get out of its way.
    function enableService() { Store.bluetoothBootId = bootId.text().trim(); Dash.closeThen(["systemctl", "enable", "--now", "bluetooth"]) }

    // "boot: off" is applied here, once per boot, instead of editing /etc/bluetooth/main.conf as root.
    FileView { id: bootId; path: "/proc/sys/kernel/random/boot_id"; blockLoading: true }
    onAdapterChanged: {
        const id = bootId.text().trim()
        if (!adapter || Store.bluetoothBootId === id) return
        Store.bluetoothBootId = id
        adapter.enabled = Store.bluetoothAtBoot
    }
}
