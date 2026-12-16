// Top apps by CPU and memory (see processes.py).
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: procs
    property var cpu: []
    property var mem: []
    Process {
        running: Dash.open
        command: [Quickshell.shellPath("services/processes.py")]
        stdout: SplitParser { onRead: line => { const d = JSON.parse(line); procs.cpu = d.cpu; procs.mem = d.mem } }
    }
    // Asks the app to quit. Checks the start time first, so a reused PID is never hit.
    function end(p) {
        Quickshell.execDetached(["sh", "-c", `[ "$(sed 's/.*) //' "/proc/$1/stat" | cut -d' ' -f20)" = "$2" ] && kill -TERM "$1"`, "end", String(p.pid), String(p.start)])
    }
}
