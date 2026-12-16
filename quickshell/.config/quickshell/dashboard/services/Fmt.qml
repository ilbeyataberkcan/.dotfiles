pragma Singleton
import QtQuick
import Quickshell

Singleton {
    function bytes(n) { // sizes as disks are sold and df -h shows them: 476 GB, 1.8 TB
        const u = ["B", "KB", "MB", "GB", "TB"]
        let i = 0
        while (n >= 1000 && i < 4) { n /= 1024; i++ }
        return (n < 10 && i > 2 ? n.toFixed(1) : Math.round(n)) + " " + u[i]
    }
    function rate(n) { return n >= 1e6 ? (n / 1e6).toFixed(1) + " MB/s" : Math.round(n / 1000) + " KB/s" }
    function time(s) {
        s = Math.max(0, Math.floor(s))
        const h = Math.floor(s / 3600), m = Math.floor(s / 60) % 60, sec = String(s % 60).padStart(2, "0")
        return h ? `${h}:${String(m).padStart(2, "0")}:${sec}` : `${m}:${sec}`
    }
    function clock(ms) { // today: 21:40, older: 12 Dec
        const d = new Date(ms)
        return d.toDateString() === new Date().toDateString() ? Qt.formatTime(d, "HH:mm") : Qt.formatDate(d, "d MMM")
    }
    function ago(ms) {
        const m = Math.max(0, Math.floor((Date.now() - ms) / 60000))
        return m < 1 ? "just now" : m < 60 ? `${m} min ago` : m < 1440 ? `${Math.floor(m / 60)} h ago` : `${Math.floor(m / 1440)} d ago`
    }
}
