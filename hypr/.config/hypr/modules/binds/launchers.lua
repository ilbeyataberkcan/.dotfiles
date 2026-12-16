local apps = require("modules.apps")
local mod = apps.mainMod

local waybar_control = "$HOME/scripts/waybar/control.sh"

hl.bind(mod .. " + Q", hl.dsp.exec_cmd(apps.terminal))
hl.bind(mod .. " + E", hl.dsp.exec_cmd(apps.fileManager))
hl.bind(mod .. " + R", hl.dsp.exec_cmd(apps.menu))
hl.bind(mod .. " + B", hl.dsp.exec_cmd(apps.browser))
hl.bind(mod .. " + CTRL + D", hl.dsp.exec_cmd("$HOME/.local/bin/openwhispr"))

-- T3 Code: summon the running window to the current workspace, else launch it
hl.bind(mod .. " + T", function()
    local win = hl.get_windows({ class = "com.t3tools.T3Code" })[1]
    if not win then return hl.exec_cmd("t3code-nightly") end
    hl.dispatch(hl.dsp.window.move({ workspace = hl.get_active_workspace().id, window = win, follow = true }))
    hl.dispatch(hl.dsp.focus({ window = win }))
end)

-- Waybar popups
hl.bind(mod .. " + F9",  hl.dsp.exec_cmd(waybar_control .. " system-resources toggle"))
hl.bind(mod .. " + F10", hl.dsp.exec_cmd(waybar_control .. " tray-actions toggle"))
hl.bind(mod .. " + F11", hl.dsp.exec_cmd("qs -c dashboard ipc call dashboard toggle")) -- Quickshell dashboard (Escape also hides it); SUPER + D stays free for dictation
hl.bind(mod .. " + F12", hl.dsp.exec_cmd(waybar_control .. " workspace-popup peek"))


hl.bind(mod .. " + SHIFT + L", hl.dsp.exec_cmd("hyprlock -q --grace 3 --immediate-render"))

-- Clipboard history
-- hl.bind(mod .. " + V", hl.dsp.exec_cmd("cliphist list | wofi --dmenu --pre-display-cmd \"echo '%s' | cut -f 2\" | cliphist decode | wl-copy"))

-- Screenshots (clipboard only)
hl.bind(mod .. " + Print",         hl.dsp.exec_cmd("hyprshot -m window --clipboard-only")) -- window
hl.bind("Print",                   hl.dsp.exec_cmd("hyprshot -m output --clipboard-only")) -- monitor
hl.bind(mod .. " + SHIFT + P",     hl.dsp.exec_cmd("hyprshot -m region --clipboard-only")) -- region

-- T3 Code window capture (global shortcut)
hl.bind("CTRL + SHIFT + 2", hl.dsp.global("com.t3tools.T3Code:capture-window"))
