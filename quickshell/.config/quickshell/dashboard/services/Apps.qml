// App identity: icon, display name, initials and tile hue.
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    readonly property var hues: ({ spotify: 145, zen: 22, discord: 235, mpv: 290, obs: 0, carla: 330, kitty: 40, ghostty: 40, bitwarden: 215, wispr: 270, steam: 210, syncthing: 200, system: 30, quickshell: 245 })

    function key(name) { return (name || "").toLowerCase() }
    function hue(name) {
        const k = key(name)
        for (const app in hues) if (k.startsWith(app)) return hues[app]
        let h = 0
        for (const c of k) h = (h * 31 + c.charCodeAt(0)) % 360
        return h
    }
    function initials(name) {
        const words = (name || "?").replace(/[^\p{L}\p{N} ]/gu, " ").trim().split(/\s+/)
        return (words.length > 1 ? words[0][0] + words[1][0] : words[0].slice(0, 2)).toUpperCase().replace(/^(.)(.)$/, (_, a, b) => a + b.toLowerCase())
    }
    // Reading `applications` re-runs bindings once the desktop entries have loaded.
    function entry(name) { return name && DesktopEntries.applications.values.length ? DesktopEntries.heuristicLookup(name) : null }
    function label(name) { return entry(name)?.name.replace(/ \(Launcher\)$/, "") || name || "Unknown" }
    // Icon name, path or URL -> image source, "" when there is none.
    function source(icon) {
        if (!icon) return ""
        if (icon.startsWith("/")) return "file://" + icon
        if (icon.includes("://")) return icon
        return Quickshell.hasThemeIcon(icon) ? Quickshell.iconPath(icon) : ""
    }
    function icon(name) { return source(entry(name)?.icon) || (name?.startsWith("/") ? "" : source(key(name))) }
    // Search score, higher is better, 0 = no match: prefix > word start > substring > in-order letters (launcher's).
    function score(text, q) {
        if (!text) return 0
        const s = text.toLowerCase(), i = s.indexOf(q)
        if (i === 0) return 100
        if (i > 0) return /[\s\-_.]/.test(s[i - 1]) ? 80 : 60
        let j = 0
        for (let k = 0; k < s.length && j < q.length; k++) if (s[k] === q[j]) j++
        return j === q.length ? 20 : 0
    }
    // Names a desktop entry's sound can carry: id, name, window class and command (zen.desktop -> zen, Zen Browser, zen-browser).
    function keysOf(e) {
        const cmd = (e.command[0] ?? "").split("/").pop()
        return [e.id, e.name, e.startupClass, /^(env|flatpak|sh|bash|gtk-launch)$/.test(cmd) ? "" : cmd].filter(s => s) // launchers name no app
    }
    // Do two names from different services (Mpris, Pipewire, Hyprland) mean the same app?
    function same(a, b) {
        const strip = s => key(s).replace(/\.desktop$|-bin$|\.bin$/g, "").replace(/^[a-z][\w-]*\.[\w-]+\.(?:[\w-]+\.)*(?=[a-z][\w-]*$)/, "").replace(/[^a-z0-9]/g, "") // com.vendor.App -> app
        a = strip(a); b = strip(b)
        return a.length > 1 && b.length > 1 && (a === b || a.startsWith(b) || b.startsWith(a))
    }
}
