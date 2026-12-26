// CPU, GPU, memory, disks and network traffic. Histories keep filling while hidden, so graphs are ready on open.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: sys
    readonly property var mounts: ["/", "/Mergen"] // mounts that don't exist on a machine are skipped

    property string cpuModel
    property real cpu: 0          // 0..1
    property var cores: []        // 0..1 each
    property real ghz: 0
    property real cpuTemp: 0
    property var cpuHistory: []

    property string gpuState: "none" // none | off (asleep) | on
    property bool gpuHybrid: false
    property string gpuName
    property real gpu: 0          // 0..1
    property real gpuTemp: 0
    property real gpuGhz: 0
    property real vramUsed: 0     // MiB
    property real vramTotal: 0
    property var gpuHistory: []

    property real memUsed: 0      // KiB
    property real memTotal: 1
    property real swapUsed: 0
    property real swapTotal: 0
    property var memHistory: []

    property var disks: []        // [{ device, mount, size, free, used (0..1) }], bytes
    property var diskRates: ({})  // device -> { read, write } bytes/s

    property string iface         // set by Wifi
    property real down: 0         // bytes/s
    property real up: 0
    property var downHistory: []
    property var upHistory: []

    property real uptime: 0       // s

    // --- sampling ---
    property var prevCpu: ({})
    property var prevIo: null
    property var prevNet: null
    property var alerted: ({})
    property int tick: 0

    function read(file) { file.reload(); return file.text() }
    function push(list, value) { return list.concat(value).slice(-30) }

    function sample() {
        const now = Date.now()
        const fraction = (name, line) => {
            const t = line.trim().split(/\s+/).slice(1, 9).map(Number)
            const idle = t[3] + t[4], total = t.reduce((a, b) => a + b, 0), p = prevCpu[name]
            prevCpu[name] = { idle, total }
            return p && total > p.total ? 1 - (idle - p.idle) / (total - p.total) : 0
        }
        const lines = read(statFile).split("\n").filter(l => l.startsWith("cpu"))
        cpu = fraction("cpu", lines[0])
        cores = lines.slice(1).map((l, i) => fraction(i, l))

        const mem = {}
        for (const l of read(memFile).split("\n")) { const m = l.match(/^(\w+):\s+(\d+)/); if (m) mem[m[1]] = Number(m[2]) }
        memTotal = mem.MemTotal; memUsed = mem.MemTotal - mem.MemAvailable
        swapTotal = mem.SwapTotal; swapUsed = mem.SwapTotal - mem.SwapFree

        const net = read(netFile).split("\n").find(l => l.trim().startsWith(iface + ":"))
        if (net && iface) {
            const v = net.split(":")[1].trim().split(/\s+/).map(Number), cur = { now, iface, rx: v[0], tx: v[8] }
            if (prevNet?.iface === iface && now > prevNet.now) {
                down = Math.max(0, (cur.rx - prevNet.rx) * 1000 / (now - prevNet.now))
                up = Math.max(0, (cur.tx - prevNet.tx) * 1000 / (now - prevNet.now))
            }
            prevNet = cur
        } else { down = up = 0 }

        if (Dash.open) {
            const info = read(infoFile), mhz = (info.match(/^cpu MHz.*$/gm) ?? []).map(l => Number(l.split(":")[1]))
            if (mhz.length) ghz = mhz.reduce((a, b) => a + b, 0) / mhz.length / 1000
            if (!cpuModel) cpuModel = (info.match(/^model name\s*: (.+)$/m)?.[1] ?? "CPU").replace(/\(R\)|\(TM\)/g, "").replace(/^\d+th Gen |AMD |Intel |Core |CPU.*$|@.*$|\d+-Core Processor|Processor| with .*$/g, "").replace(/\s+/g, " ").trim()
            if (tempFile.path) cpuTemp = Number(read(tempFile)) / 1000
            uptime = Number(read(uptimeFile).split(" ")[0])
            const io = { now }
            for (const l of read(ioFile).split("\n")) { const f = l.trim().split(/\s+/); io[f[2]] = { r: f[5] * 512, w: f[9] * 512 } }
            if (prevIo && now > prevIo.now) {
                const rates = {}
                for (const d of disks) if (io[d.device] && prevIo[d.device])
                    rates[d.device] = { read: (io[d.device].r - prevIo[d.device].r) * 1000 / (now - prevIo.now), write: (io[d.device].w - prevIo[d.device].w) * 1000 / (now - prevIo.now) }
                diskRates = rates
            }
            prevIo = io
        }
        if (++tick % 2 === 0 || !Dash.open) { // one point every 2 s
            cpuHistory = push(cpuHistory, cpu)
            memHistory = push(memHistory, memUsed / memTotal)
            if (gpuState === "on") gpuHistory = push(gpuHistory, gpu)
            downHistory = push(downHistory, down)
            upHistory = push(upHistory, up)
        }
    }

    FileView { id: statFile; path: "/proc/stat"; blockLoading: true }
    FileView { id: memFile; path: "/proc/meminfo"; blockLoading: true }
    FileView { id: netFile; path: "/proc/net/dev"; blockLoading: true }
    FileView { id: infoFile; path: "/proc/cpuinfo"; blockLoading: true }
    FileView { id: ioFile; path: "/proc/diskstats"; blockLoading: true }
    FileView { id: uptimeFile; path: "/proc/uptime"; blockLoading: true }
    FileView { id: tempFile; blockLoading: true }

    Timer {
        interval: Dash.open ? 1000 : 2000
        running: true; repeat: true; triggeredOnStart: true
        onTriggered: sys.sample()
    }
    Connections { target: Dash; function onOpenChanged() { sys.prevIo = null; if (Dash.open) df.running = true } }
    Timer { interval: 30000; running: true; repeat: true; triggeredOnStart: true; onTriggered: df.running = true }

    Process { // the CPU sensor's hwmon number changes between boots
        running: true
        command: ["sh", "-c", `for h in /sys/class/hwmon/*; do case "$(cat "$h/name")" in k10temp|coretemp|zenpower|cpu_thermal) echo "$h/temp1_input"; exit;; esac; done`]
        stdout: StdioCollector { onStreamFinished: tempFile.path = text.trim() }
    }
    Process {
        id: df
        command: ["sh", "-c", `df -B1 --output=source,size,used,avail,target "$@" 2>/dev/null | tail -n +2 | while read -r s z u a t; do echo "$(basename "$(readlink -f "$s")") $z $u $a $t"; done`, "df", ...sys.mounts]
        stdout: StdioCollector {
            onStreamFinished: {
                const seen = {}
                sys.disks = text.trim().split("\n").filter(l => l).map(l => l.split(" ")).filter(f => !seen[f[0]] && (seen[f[0]] = true))
                    .map(([device, size, used, free, ...mount]) => ({ device, mount: mount.join(" "), size: Number(size), free: Number(free), used: used / (Number(used) + Number(free)) }))
                for (const d of sys.disks) {
                    if (d.used <= 0.9) { delete sys.alerted[d.mount]; continue }
                    if (sys.alerted[d.mount]) continue
                    sys.alerted[d.mount] = true
                    Quickshell.execDetached(["sh", "-c", `[ "$(notify-send -u critical -a System -A du="Open disk usage" "$1" "$2")" = du ] && exec ghostty -e sh -c 'du -xh --max-depth=2 "$1" 2>/dev/null | sort -rh | less' du "$3"`,
                        "alert", `${d.mount} is ${Math.round(d.used * 100)}% full`, `${Fmt.bytes(d.free)} left. Large writes may fail.`, d.mount])
                }
            }
        }
    }
    Process {
        id: gpuProc
        running: !sys.gpuHybrid || Dash.open
        command: [Quickshell.shellPath("services/gpu.sh")]
        stdout: SplitParser {
            onRead: line => {
                if (line === "hybrid") { sys.gpuHybrid = true; return }
                if (line === "none" || line === "off") { sys.gpuState = line; return }
                const [util, temp, clock, used, total, ...name] = line.replace(/^gpu /, "").replace(/,/g, "").split(/\s+/)
                if (isNaN(util)) return
                sys.gpuState = "on"
                sys.gpuName = name.join(" ").replace(/NVIDIA |GeForce /g, "")
                sys.gpu = util / 100; sys.gpuTemp = Number(temp); sys.gpuGhz = clock / 1000
                sys.vramUsed = Number(used); sys.vramTotal = Number(total)
            }
        }
    }
}
