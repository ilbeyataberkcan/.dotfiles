-- Unreal Editor windows live together on one numbered workspace.
-- The first UE window opens (silently) on the lowest empty workspace; later ones join it,
-- and when the main (tiled) editor is moved, its floating windows follow.

local function is_ue(w)
    return w and w.class == "UnrealEditor" and w.workspace ~= nil and w.workspace.id ~= nil
end

local function first_empty_workspace()
    local used = {}
    for _, w in ipairs(hl.get_windows({}) or {}) do
        if w.workspace and w.workspace.id then used[w.workspace.id] = true end
    end
    local id = 1
    while used[id] do id = id + 1 end
    return id
end

local function send(win, ws_id)
    if win.workspace.id ~= ws_id then
        hl.dispatch(hl.dsp.window.move({ workspace = ws_id, window = win, follow = false }))
    end
end

hl.on("window.open", function(win)
    if not is_ue(win) then return end
    local home
    for _, w in ipairs(hl.get_windows({ class = "UnrealEditor" }) or {}) do
        if w.address ~= win.address and is_ue(w) then
            if not w.floating then home = w.workspace.id; break end
            home = home or w.workspace.id
        end
    end
    send(win, home or first_empty_workspace())
end)

hl.on("window.move_to_workspace", function(win)
    if not is_ue(win) or win.floating then return end
    for _, w in ipairs(hl.get_windows({ class = "UnrealEditor" }) or {}) do
        if w.address ~= win.address and is_ue(w) and w.floating then send(w, win.workspace.id) end
    end
end)
