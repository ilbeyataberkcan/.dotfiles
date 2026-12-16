//@ pragma IconTheme breeze-dark
// App launcher — run with: qs -c launcher
// Toggle: qs -c launcher ipc call launcher toggle   (Escape or a click outside also hides it)
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets

ShellRoot {
    id: root

    // ── Synapsys design tokens (docs/Design/colors_and_type.css) ────────────────
    readonly property QtObject t: QtObject {
        readonly property color bgCanvas: "#070708"          // --bg-canvas (app background)
        readonly property color bgSurface: "#252320"         // --bg-surface
        readonly property color bgSurfaceRaised: "#2c2a25"   // --bg-surface-raised
        readonly property color bgDialog: "#302d27"          // --bg-dialog
        readonly property color bgInset: "#1a1813"           // --bg-surface-inset
        readonly property color overlay: Qt.rgba(7 / 255, 7 / 255, 8 / 255, 0.55) // --bg-overlay, lighter so the blur shows
        readonly property color borderSubtle: Qt.rgba(1, 1, 1, 0.06)
        readonly property color borderDefault: Qt.rgba(1, 1, 1, 0.10)
        readonly property color borderStrong: Qt.rgba(1, 1, 1, 0.18)
        readonly property color textPrimary: "#f1f1f5"
        readonly property color textSecondary: "#a8a8b5"
        readonly property color textMuted: "#6d6d80"         // --text-tertiary
        readonly property color accent: "#4845ff"            // --accent-500
        readonly property color accentHover: "#6a67ff"       // --accent-400
        readonly property color accentRing: Qt.rgba(72 / 255, 69 / 255, 1, 0.25)
        readonly property color selectionFill: Qt.rgba(72 / 255, 69 / 255, 1, 0.18)
        // Brand sans is Inter; fall back to the system sans while it isn't installed.
        readonly property string sans: Qt.fontFamilies().includes("Inter") ? "Inter" : "DejaVu Sans"
        readonly property string mono: "JetBrainsMono Nerd Font" // installed family name; plain "JetBrains Mono" falls back to DejaVu
        readonly property int radiusControl: 6               // --radius-sm
        readonly property int radiusCard: 10
        readonly property int durFast: 160                   // --dur-fast
    }

    readonly property int cardWidth: 640                     // --container-sm
    readonly property int rowHeight: 48
    readonly property int maxRows: 8

    property bool shown: false
    readonly property string query: input.text

    IpcHandler {
        target: "launcher"
        function toggle(): void { root.shown = !root.shown }
        function show(): void { root.shown = true }
        function hide(): void { root.shown = false }
    }

    // Layer blur needs decoration:blur:enabled, which decoration.lua keeps off (same approach as dashboard/).
    // shortcut: restores blur to "off" on hide, update if decoration.lua ever enables blur.
    onShownChanged: {
        Quickshell.execDetached(["hyprctl", "eval", `hl.config({ decoration = { blur = { enabled = ${shown} } } })`])
        if (shown) { input.text = ""; list.currentIndex = 0 }
    }

    // Recently launched desktop-entry ids, newest first; ranked above the rest.
    FileView {
        id: recentFile
        path: Quickshell.statePath("recent.json")
        JsonAdapter { id: recent; property var ids: [] }
    }

    // Higher is better, 0 = no match. Prefix > word start > substring > in-order subsequence.
    function score(text, q) {
        if (!text) return 0
        const s = text.toLowerCase()
        const i = s.indexOf(q)
        if (i === 0) return 100
        if (i > 0) return /[\s\-_.]/.test(s[i - 1]) ? 80 : 60
        let j = 0
        for (let k = 0; k < s.length && j < q.length; k++) if (s[k] === q[j]) j++
        return j === q.length ? 20 : 0
    }

    readonly property var results: {
        const q = query.trim().toLowerCase()
        const ids = recent.ids
        const out = []
        for (const e of DesktopEntries.applications.values) {
            if (e.noDisplay) continue
            const r = ids.indexOf(e.id)
            const bonus = r < 0 ? 0 : 10 - Math.min(r, 9) // recent: up to +10
            const s = q === "" ? 1 : Math.max(score(e.name, q) * 3, score(e.genericName, q) * 2,
                                              ...e.keywords.map(k => score(k, q)))
            if (s > 0) out.push({ e, s: s + bonus })
        }
        out.sort((a, b) => b.s - a.s || a.e.name.localeCompare(b.e.name))
        return out.map(x => x.e)
    }

    function launch(entry) {
        if (!entry) return
        entry.execute()
        recent.ids = [entry.id, ...recent.ids.filter(id => id !== entry.id)].slice(0, 20)
        recentFile.writeAdapter()
        shown = false
    }

    PanelWindow {
        visible: root.shown
        screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? null
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "qs-launcher" // blurred by hypr/modules/rules/layers.lua
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        color: root.t.overlay

        MouseArea { anchors.fill: parent; onClicked: root.shown = false }

        Rectangle {
            id: card
            anchors.horizontalCenter: parent.horizontalCenter
            y: Math.round(parent.height * 0.2) // fixed top edge so the card doesn't jump while results change
            width: root.cardWidth
            height: col.implicitHeight
            radius: root.t.radiusCard
            color: root.t.bgDialog
            border.color: root.t.borderDefault

            MouseArea { anchors.fill: parent } // swallow clicks so they don't reach the scrim

            Column {
                id: col
                width: parent.width

                // ── Search field ──────────────────────────────────────────────
                Item {
                    width: parent.width
                    height: 64

                    Rectangle {
                        id: field
                        anchors { fill: parent; margins: 12 }
                        radius: root.t.radiusControl
                        color: root.t.bgCanvas
                        border.color: input.activeFocus ? root.t.accent : root.t.borderDefault
                        Behavior on border.color { ColorAnimation { duration: root.t.durFast } }

                        Rectangle { // 3px focus ring, like .fi.focused
                            anchors { fill: parent; margins: -3 }
                            radius: parent.radius + 3
                            color: "transparent"
                            border { width: 3; color: root.t.accentRing }
                            visible: input.activeFocus
                        }

                        Canvas { // Lucide "search", 1.5 stroke
                            id: glyph
                            anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
                            width: 18; height: 18
                            onPaint: {
                                const c = getContext("2d")
                                const k = width / 24
                                c.reset()
                                c.strokeStyle = root.t.textSecondary
                                c.lineWidth = 1.5 * k * 1.33
                                c.lineCap = "round"
                                c.beginPath(); c.arc(11 * k, 11 * k, 8 * k, 0, Math.PI * 2); c.stroke()
                                c.beginPath(); c.moveTo(21 * k, 21 * k); c.lineTo(16.65 * k, 16.65 * k); c.stroke()
                            }
                        }

                        TextInput {
                            id: input
                            anchors { left: glyph.right; leftMargin: 10; right: countLabel.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
                            focus: root.shown
                            color: root.t.textPrimary
                            selectionColor: root.t.selectionFill
                            selectedTextColor: root.t.textPrimary
                            font { family: root.t.sans; pixelSize: 15 }
                            clip: true

                            Text {
                                visible: !input.text
                                text: "Search applications"
                                color: root.t.textMuted
                                font: input.font
                            }

                            Keys.onReleased: event => {
                                if (event.key === Qt.Key_Escape && !event.isAutoRepeat) { root.shown = false; event.accepted = true }
                            }
                            Keys.onPressed: event => {
                                const n = list.count
                                switch (event.key) {
                                case Qt.Key_Escape: break // hide on release, or the held key leaks to the app underneath
                                case Qt.Key_Down:
                                case Qt.Key_Tab: if (n) list.currentIndex = (list.currentIndex + 1) % n; break
                                case Qt.Key_Up:
                                case Qt.Key_Backtab: if (n) list.currentIndex = (list.currentIndex - 1 + n) % n; break
                                case Qt.Key_Return:
                                case Qt.Key_Enter: root.launch(root.results[list.currentIndex]); break
                                default: return
                                }
                                event.accepted = true
                            }
                        }

                        Text {
                            id: countLabel
                            anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                            text: list.count
                            color: root.t.textMuted
                            font { family: root.t.mono; pixelSize: 11 }
                        }
                    }
                }

                // ── Section label ─────────────────────────────────────────────
                Text {
                    x: 16
                    height: 24
                    verticalAlignment: Text.AlignVCenter
                    text: root.query ? "RESULTS" : "APPLICATIONS"
                    color: root.t.textMuted
                    font { family: root.t.mono; pixelSize: 10; letterSpacing: 1.2; weight: Font.Medium }
                }

                // ── Results ───────────────────────────────────────────────────
                ListView {
                    id: list
                    x: 8
                    width: parent.width - 16
                    height: Math.max(1, Math.min(count, root.maxRows)) * root.rowHeight
                    clip: true
                    model: root.results
                    onModelChanged: currentIndex = 0 // after the new model lands, so the top match is selected
                    boundsBehavior: Flickable.StopAtBounds
                    highlightMoveDuration: 0

                    delegate: Rectangle {
                        id: row
                        required property var modelData
                        required property int index
                        readonly property bool selected: ListView.isCurrentItem
                        width: ListView.view.width
                        height: root.rowHeight
                        radius: root.t.radiusControl
                        color: selected ? root.t.selectionFill : hover.hovered ? root.t.bgSurfaceRaised : "transparent"
                        border.color: selected ? Qt.rgba(72 / 255, 69 / 255, 1, 0.5) : "transparent"

                        HoverHandler { id: hover }
                        TapHandler { onTapped: root.launch(row.modelData) }

                        IconImage {
                            id: icon
                            anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
                            implicitSize: 28
                            source: Quickshell.iconPath(row.modelData.icon, "application-x-executable")
                        }

                        Column {
                            anchors { left: icon.right; leftMargin: 12; right: meta.left; rightMargin: 12; verticalCenter: parent.verticalCenter }
                            spacing: 1
                            Text {
                                width: parent.width
                                text: row.modelData.name
                                color: root.t.textPrimary
                                elide: Text.ElideRight
                                font { family: root.t.sans; pixelSize: 14; weight: Font.Medium }
                            }
                            Text {
                                width: parent.width
                                visible: text !== ""
                                text: row.modelData.genericName || row.modelData.comment
                                color: root.t.textSecondary
                                elide: Text.ElideRight
                                font { family: root.t.sans; pixelSize: 12 }
                            }
                        }

                        Text {
                            id: meta
                            anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                            text: row.selected ? "↵ OPEN" : recent.ids.includes(row.modelData.id) ? "RECENT" : ""
                            color: row.selected ? root.t.accentHover : root.t.textMuted
                            font { family: root.t.mono; pixelSize: 10; letterSpacing: 1.0 }
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        visible: list.count === 0
                        text: "No matching applications"
                        color: root.t.textMuted
                        font { family: root.t.sans; pixelSize: 13 }
                    }
                }

                // ── Footer key hints ──────────────────────────────────────────
                Item { width: 1; height: 8 }
                Rectangle { width: parent.width; height: 1; color: root.t.borderSubtle }
                Row {
                    x: 16
                    height: 36
                    spacing: 16
                    Repeater {
                        model: [["↑↓", "NAVIGATE"], ["↵", "OPEN"], ["ESC", "CLOSE"]]
                        Row {
                            required property var modelData
                            anchors.verticalCenter: parent?.verticalCenter
                            spacing: 6
                            Rectangle { // kbd chip
                                width: key.implicitWidth + 10; height: 18
                                radius: 4
                                color: root.t.bgCanvas
                                border.color: root.t.borderDefault
                                Text {
                                    id: key
                                    anchors.centerIn: parent
                                    text: modelData[0]
                                    color: root.t.textSecondary
                                    font { family: root.t.mono; pixelSize: 10 }
                                }
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: modelData[1]
                                color: root.t.textMuted
                                font { family: root.t.mono; pixelSize: 10; letterSpacing: 1.0 }
                            }
                        }
                    }
                }
            }
        }
    }
}
