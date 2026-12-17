// Icon paths on a 24x24 grid, drawn by Icon.qml. Filled ones are listed in `filled`.
pragma Singleton
import QtQuick
import qs
import Quickshell

Singleton {
    readonly property var filled: ["play", "pause", "next", "previous"]
    readonly property var paths: ({
        warning: "M10.3 3.9 1.8 18a2 2 0 0 0 1.7 3h17a2 2 0 0 0 1.7-3L13.7 3.9a2 2 0 0 0-3.4 0z M12 9v4 M12 17h.01",
        info: "M3 12a9 9 0 1 0 18 0a9 9 0 1 0-18 0 M12 11v5 M12 8h.01",
        volume: "M11 5 6 9H2v6h4l5 4V5z M15.5 8.5a5 5 0 0 1 0 7",
        muted: "M11 5 6 9H2v6h4l5 4V5z M22 9l-6 6 M16 9l6 6",
        refresh: "M20 12a8 8 0 1 1-2.3-5.7 M20 4v5h-5",
        search: "M4 11a7 7 0 1 0 14 0a7 7 0 1 0-14 0 M20 20l-3.5-3.5",
        shield: "M12 3 4 6v6c0 5 3.5 8 8 9 4.5-1 8-4 8-9V6z",
        lock: "M7 11h10a2 2 0 0 1 2 2v6a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2v-6a2 2 0 0 1 2-2z M8 11V8a4 4 0 0 1 8 0v3",
        power: "M12 3v8 M6.3 6.3a8 8 0 1 0 11.4 0",
        logout: "M15 4h3a2 2 0 0 1 2 2v12a2 2 0 0 1-2 2h-3 M10 17l5-5-5-5 M15 12H3",
        moon: "M20 14.5A8 8 0 0 1 9.5 4 8 8 0 1 0 20 14.5z",
        wifi: "M2 8.5a15 15 0 0 1 20 0 M5 12a10 10 0 0 1 14 0 M8.5 15.5a5 5 0 0 1 7 0 M12 19h.01",
        bluetooth: "M7 7l10 10-5 5V2l5 5L7 17",
        eye: "M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7S2 12 2 12z M9 12a3 3 0 1 0 6 0a3 3 0 1 0-6 0",
        close: "M6 6l12 12 M18 6 6 18",
        copy: "M11 9h7a2 2 0 0 1 2 2v7a2 2 0 0 1-2 2h-7a2 2 0 0 1-2-2v-7a2 2 0 0 1 2-2z M5 15V6a2 2 0 0 1 2-2h9",
        check: "M5 12l5 5 9-10",
        left: "M15 18l-6-6 6-6",
        right: "M9 18l6-6-6-6",
        up: "M6 15l6-6 6 6",
        down: "M6 9l6 6 6-6",
        play: "M7 4v16l13-8z",
        pause: "M6 4h4v16H6z M14 4h4v16h-4z",
        previous: "M6 5h2v14H6z M20 5v14L9 12z",
        next: "M16 5h2v14h-2z M4 5v14l11-7z",
        note: "M9 18V5l11-2v13 M3 18a3 3 0 1 0 6 0a3 3 0 1 0-6 0 M14 16a3 3 0 1 0 6 0a3 3 0 1 0-6 0",
        camera: "M16 13l5.2 3.5a.5.5 0 0 0 .8-.4V7.9a.5.5 0 0 0-.75-.43L16 10.5 M4 6h10a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2z",
        mic: "M12 3a3 3 0 0 0-3 3v6a3 3 0 0 0 6 0V6a3 3 0 0 0-3-3z M19 11a7 7 0 0 1-14 0 M12 18v3",
        video: "M4 5h16v14H4z M10 9l5 3-5 3z",
        headphones: "M4 14v-2a8 8 0 0 1 16 0v2 M4 14h3v6H5a1 1 0 0 1-1-1z M20 14h-3v6h2a1 1 0 0 0 1-1z",
        keyboard: "M3 6h18v12H3z M7 10h.01 M11 10h.01 M15 10h.01 M8 14h8",
        mouse: "M12 3a6 6 0 0 1 6 6v6a6 6 0 0 1-12 0V9a6 6 0 0 1 6-6z M12 7v3",
        gamepad: "M7 7h10a5 5 0 0 1 5 5v2a3 3 0 0 1-5.5 1.5h-9A3 3 0 0 1 2 14v-2a5 5 0 0 1 5-5z M7 10v3 M5.5 11.5h3 M16 11h.01 M18 13h.01",
        phone: "M8 3h8a1 1 0 0 1 1 1v16a1 1 0 0 1-1 1H8a1 1 0 0 1-1-1V4a1 1 0 0 1 1-1z M11 18h2",
        battery: "M3 8h15v8H3z M21 11v2"
    })
}
