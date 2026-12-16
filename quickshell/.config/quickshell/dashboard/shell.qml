//@ pragma IconTheme breeze-dark
// System dashboard and notification daemon. Run: qs -c dashboard
// Toggle (Super+F11): qs -c dashboard ipc call dashboard toggle
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import qs.services

ShellRoot {
    id: root

    IpcHandler {
        target: "dashboard"
        function toggle(): void { Dash.open ? Dash.close() : Dash.open = true }
        function show(): void { Dash.open = true }
        function hide(): void { Dash.close() }
    }

    // Services that must run from login, not from the first time the dashboard opens.
    readonly property var eager: [Sys.tick, Notifs.list, Audio.chosen, Media.players, Clip.paused, Bt.service, Wifi.known, Vpn.installed]

    // Layer blur needs decoration:blur:enabled, which decoration.lua keeps off so translucent windows stay unblurred.
    // shortcut: restores blur to "off" on hide, update if decoration.lua ever enables blur.
    function syncBlur(): void { Quickshell.execDetached(["hyprctl", "eval", `hl.config({ decoration = { blur = { enabled = ${Dash.open} } } })`]) }
    Component.onCompleted: syncBlur()
    Connections { target: Dash; function onOpenChanged() { root.syncBlur(); if (Dash.open) content.focusFirst() } }

    PanelWindow {
        visible: Dash.open
        screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "qs-dashboard" // blurred by hypr/modules/rules/layers.lua
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        color: "transparent"
        Dashboard { id: content; anchors.fill: parent }
    }

    Popups {}
}
