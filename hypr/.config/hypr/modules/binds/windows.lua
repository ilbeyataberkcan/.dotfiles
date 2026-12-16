local mod = require("modules.apps").mainMod

hl.bind(mod .. " + C",           hl.dsp.window.close())
hl.bind(mod .. " + SHIFT + M",   hl.dsp.exit())
hl.bind(mod .. " + SHIFT + F",   hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + P",           hl.dsp.window.pseudo()) -- dwindle
hl.bind("CTRL + F11",            hl.dsp.window.fullscreen({ mode = "maximized" }))

-- Move focus (vim keys). With nothing focused (e.g. after a focused window closed),
-- focus the last-used window on this workspace, else its first window, instead of doing nothing.
local function focus_dir(direction)
    return function()
        if hl.get_active_window() then
            return hl.dispatch(hl.dsp.focus({ direction = direction }))
        end
        -- Only tiled windows: pinned floating overlays (e.g. Wispr Flow's status pill) would pull the cursor away.
        local ws = hl.get_active_workspace().id
        local last = hl.get_last_window()
        if last and not last.floating and last.workspace and last.workspace.id == ws then
            return hl.dispatch(hl.dsp.focus({ window = last }))
        end
        for _, w in ipairs(hl.get_windows({ workspace = ws }) or {}) do
            if not w.floating then return hl.dispatch(hl.dsp.focus({ window = w })) end
        end
    end
end
hl.bind(mod .. " + H", focus_dir("left"))
hl.bind(mod .. " + L", focus_dir("right"))
hl.bind(mod .. " + K", focus_dir("up"))
hl.bind(mod .. " + J", focus_dir("down"))

-- Move/resize windows with mod + LMB/RMB and dragging
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
