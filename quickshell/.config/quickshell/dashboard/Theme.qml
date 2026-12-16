// Design tokens from the approved design. Sizes are px at 1920x1080; Dashboard.qml scales the whole scene.
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root

    // ---------- backdrop ----------
    readonly property color scrim: Qt.rgba(0, 0, 0, 0.45)      // full-screen dim under the content; Hyprland blurs behind it

    // ---------- surfaces (darkest to lightest) ----------
    readonly property color inset: "#1a1813"        // slider tracks, switch off, inputs, icon wells, pressed fill
    readonly property color tileSecondary: "#1f1d1a" // top line and bottom line tiles: lower in the hierarchy
    readonly property color surface: "#252320"       // primary tiles: machine, sound, inbox, connections
    readonly property color raised: "#2c2a25"        // hover fill, notification item, occupied workspace, quiet buttons
    readonly property color clear: Qt.rgba(44/255, 42/255, 37/255, 0) // `raised` at zero alpha, so hover fills fade cleanly
    readonly property color card: "#2e2c28"          // media source card, notification card
    readonly property color cardItem: "#37342e"      // a notification on its card
    readonly property color dialogHover: "#403c35"   // the same, hovered
    readonly property color dialog: "#302d27"        // popovers, menus, tooltips, notification action buttons
    readonly property color divider: "#2f2c27"       // the one 1px line in the design: between the two disks
    readonly property color scrollThumb: "#3a372f"
    readonly property color off: "#4a4740"           // muted slider fill, unlit signal bars, spinner track
    readonly property color seekFill: "#6f6b62"      // media position fill (deliberately not the accent)
    readonly property color thumb: "#c2beb4"         // slider and seek thumb, 4x12, radius 1

    // ---------- text ----------
    readonly property color text: "#f1f1f5"          // primary
    readonly property color textSecondary: "#a8a8b5" // labels, metadata, units (about 6.7:1 on surface)
    readonly property color textMuted: "#6d6d80"     // snap ticks, drag handle, disabled text only (about 3.1:1, not for reading)
    readonly property color placeholder: "#8c8c9a"

    // ---------- accent ----------
    readonly property color accent: "#4845ff"        // fills only: never use it as text on dark (about 2.7:1)
    readonly property color accentHover: "#6a67ff"   // also the per-core bar colour
    readonly property color accentPressed: "#3b38e0"
    readonly property color accentText: "#ffffff"      // about 5.2:1 on accent
    readonly property color focusFill: Qt.rgba(72/255, 69/255, 1, 0.26)   // keyboard focus: a fill, never a ring
    readonly property color accentChip: Qt.rgba(72/255, 69/255, 1, 0.22)  // DEFAULT chip
    readonly property color accentRow: Qt.rgba(72/255, 69/255, 1, 0.12)   // clipboard "pastes next" row
    readonly property color level: "#8f8dff"         // live signal level meters

    // ---------- warning ----------
    readonly property color warning: "#f59e0b"       // about 7.3:1, fine as text
    readonly property color warningHover: "#fbb13c"
    readonly property color warningTint: Qt.rgba(245/255, 158/255, 11/255, 0.12)
    readonly property real hotThreshold: 85          // per-core bar turns warning above this %

    // App identity tiles (initials on a tinted square): hsl(h, 22%, 30%).
    // Media covers: hsl(h, 24%, 26%). Hue per app, see SPEC.md "App identity".
    function appTile(hue) { return Qt.hsla(hue / 360, 0.22, 0.30, 1) }
    function cover(hue) { return Qt.hsla(hue / 360, 0.24, 0.26, 1) }

    // ---------- radii ----------
    readonly property int radiusLarge: 10   // tiles, popovers, media cards, 40px icon wells
    readonly property int radius: 6         // buttons, rows, chips, inputs, app tiles, workspace buttons
    readonly property int radiusPlay: 8     // the 36px play/pause button
    readonly property int radiusBar: 3      // 6px progress bars
    readonly property int radiusTrack: 2    // 4px slider tracks, 3px level meters, per-core bars

    // ---------- shadows (MultiEffect or a blurred rectangle; no outlines anywhere) ----------
    readonly property var shadowTile:      ({ y: 12, blur: 32, color: Qt.rgba(0, 0, 0, 0.38) })
    readonly property var shadowSecondary: ({ y: 8,  blur: 24, color: Qt.rgba(0, 0, 0, 0.30) })
    readonly property var shadowPopover:   ({ y: 18, blur: 40, color: Qt.rgba(0, 0, 0, 0.50) })  // menus use 0.55
    readonly property var shadowTooltip:   ({ y: 14, blur: 32, color: Qt.rgba(0, 0, 0, 0.55) })

    // ---------- type ----------
    readonly property string sans: "Inter"
    readonly property string display: "Inter Display"            // 20px and up: clock, big metric numbers
    readonly property string mono: "JetBrainsMono Nerd Font"    // labels, figures, times, paths

    // Section label: mono 500, 11px, line 14, tracking 0.08em, UPPERCASE, textSecondary.
    readonly property int labelSize: 11
    readonly property real labelSpacing: 11 * 0.08
    readonly property int metricSize: 38    // weight 300 (Light), tracking -0.02em, unit beside it at 15px textSecondary
    readonly property int clockSize: 26     // weight 400, tabular figures
    readonly property int titleSize: 14     // weight 600: connection name, calendar month
    readonly property int rowSize: 13       // weight 600 app/tile names, 500 device names, 400 body
    readonly property int bodySmall: 12     // secondary lines, buttons, notification body (line 16)
    readonly property int meta: 11          // mono figures beside rows, tabs are 12
    readonly property int micro: 10         // mono timestamps, per-row stats
    readonly property int chip: 9           // VIRTUAL / DEFAULT / PLAYING chips, mono, tracking 0.06em

    // ---------- spacing ----------
    readonly property int screenPad: 32     // around everything
    readonly property int groupGap: 28      // between groups
    readonly property int tileGap: 10       // between tiles of one group
    readonly property int tilePad: 14       // inside a tile

    // ---------- motion (it must feel instant: nothing longer than 200 ms) ----------
    readonly property int fast: 120         // hover fills, colour, tab opacity
    readonly property int medium: 150       // switch knob, hover-reveal swaps
    readonly property int levelTick: 160   // level meter sampling and its linear width animation
    readonly property int decay: 200        // level meter falling to 0 when muted or silent
    readonly property int spinner: 800      // one full turn, linear, infinite

    // Tab opacity: inactive / hover / active.
    readonly property real tabIdle: 0.40
    readonly property real tabHover: 0.70
    readonly property real tabActive: 0.90
    readonly property real disabledOpacity: 0.35
    readonly property real unavailableOpacity: 0.40  // recent network or device not found after 3 checks
}
