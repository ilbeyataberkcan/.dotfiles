// Clipboard history (cliphist). Pausing sets a flag the cliphist service checks before it stores anything, so what
// was copied during a pause is never saved, not even on resume. The flag lives in /run, so a reboot resumes.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: clip
    readonly property string flag: Quickshell.env("XDG_RUNTIME_DIR") + "/cliphist-paused"
    readonly property string thumbs: Quickshell.env("XDG_RUNTIME_DIR") + "/cliphist-thumbs"
    property var items: [] // newest first: { id, text, image, color, time }
    property bool paused: false
    property string copied // id, for a moment after use

    function setPaused(p) { paused = p; Quickshell.execDetached(p ? ["touch", flag] : ["rm", "-f", flag]) }
    function use(item) {
        Quickshell.execDetached(["sh", "-c", `printf '%s\\t' "$1" | cliphist decode | wl-copy`, "use", item.id])
        copied = item.id
        done.restart()
    }
    function remove(item) { action.exec(["sh", "-c", `printf '%s\\t' "$1" | cliphist delete; rm -f "$2/$1"`, "del", item.id, thumbs]) }
    function wipe() { action.exec(["sh", "-c", `cliphist wipe; rm -rf "$1"`, "wipe", thumbs]) }
    function refresh() { if (list.running) again = true; else list.running = true }
    property bool again: false

    Timer { id: done; interval: 1400; onTriggered: clip.copied = "" }
    Process { id: action; onExited: clip.refresh() }
    Process { running: true; command: ["test", "-e", clip.flag]; onExited: code => clip.paused = code === 0 }
    Connections { target: Dash; function onOpenChanged() { if (Dash.open) clip.refresh() } }

    FileView { // the database changes on every copy
        path: (Quickshell.env("XDG_CACHE_HOME") || Quickshell.env("HOME") + "/.cache") + "/cliphist/db"
        preload: false
        watchChanges: true
        onFileChanged: settle.restart()
    }
    Timer { id: settle; interval: 120; onTriggered: clip.refresh() }

    Process {
        id: list
        running: true
        command: ["cliphist", "-preview-width", "300", "list"]
        onExited: if (clip.again) { clip.again = false; list.running = true }
        stdout: StdioCollector {
            onStreamFinished: {
                const old = Store.clipTimes, times = {}, first = Object.keys(old).length === 0
                clip.items = text.split("\n").filter(l => l.includes("\t")).map(line => {
                    const tab = line.indexOf("\t"), id = line.slice(0, tab), raw = line.slice(tab + 1).trim()
                    const image = raw.match(/^\[\[ binary data .* (png|jpe?g|gif|bmp|webp) (\d+)x(\d+) \]\]$/)
                    times[id] = old[id] ?? (first ? 0 : Date.now()) // 0: copied before the dashboard kept times
                    return { id, text: image ? `Image · ${image[2]}×${image[3]}` : raw, image: !!image, color: /^#([0-9a-f]{3}|[0-9a-f]{6})$/i.test(raw) ? raw : "", time: times[id] }
                })
                Store.clipTimes = times
            }
        }
    }
}
