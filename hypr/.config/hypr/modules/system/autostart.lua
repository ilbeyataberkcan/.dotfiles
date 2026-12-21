local apps = require("modules.apps")

hl.on("hyprland.start", function()
    -- Register the Wayland session with user systemd so desktop portals can start.
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE DISPLAY HYPRLAND_INSTANCE_SIGNATURE")
    hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE DISPLAY HYPRLAND_INSTANCE_SIGNATURE")
    hl.exec_cmd("systemctl --user start hyprland-session.target")

    hl.exec_cmd("$HOME/scripts/waybar/launch.sh")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("qs -c dashboard")     -- dashboard (SUPER + F11) and notification daemon (~/.config/quickshell/dashboard)
    hl.exec_cmd("qs -c launcher")      -- app launcher (~/.config/quickshell/launcher), toggled by SUPER + R
    hl.exec_cmd(apps.terminal)
    hl.exec_cmd("bitwarden-desktop")
    hl.exec_cmd("$HOME/.local/share/wispr-flow/WisprFlow.AppImage --opened-at-login") -- Hyprland ignores XDG autostart, so Wispr's "Start on Boot" never fires
end)
