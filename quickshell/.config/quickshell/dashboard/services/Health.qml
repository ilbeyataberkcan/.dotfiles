// Failed systemd units, system and user.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: health
    property var failed: [] // [{ unit, user, when, why }]
    Timer { interval: 30000; running: Dash.open; repeat: true; triggeredOnStart: true; onTriggered: probe.running = true }
    Process {
        id: probe
        command: ["sh", "-c", `for s in --system --user; do systemctl $s --failed --no-legend --plain | while read -r u _; do
            echo "scope=$s|$(systemctl $s show "$u" --timestamp=unix -p Id,InactiveEnterTimestamp,Result,ExecMainStatus | paste -sd'|')"; done; done`]
        stdout: StdioCollector {
            onStreamFinished: health.failed = text.trim().split("\n").filter(l => l).map(line => {
                const f = {}
                for (const kv of line.split("|")) { const i = kv.indexOf("="); f[kv.slice(0, i)] = kv.slice(i + 1) }
                return { unit: f.Id, user: f.scope === "--user", when: Number((f.InactiveEnterTimestamp || "").slice(1)) * 1000,
                         why: f.Result === "exit-code" ? "exit code " + f.ExecMainStatus : (f.Result || "failed").replace(/-/g, " ") }
            })
        }
    }
}
