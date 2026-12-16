-- Ignore maximize requests from apps.
hl.window_rule({
    name  = "suppress-maximize",
    match = { class = ".*" },

    suppress_event = "maximize",
})

-- Unreal Editor (runs under XWayland: SDL_VIDEODRIVER=x11). Every UE window has class UnrealEditor;
-- XWayland menus/tooltips are override-redirect, so Hyprland never manages them.
-- UE opens in the background and never takes focus; modules/rules/unreal-layer.lua
-- places it on the first empty numbered workspace (later UE windows join it).
hl.window_rule({
    name  = "unreal-no-focus-steal",
    match = { class = "^(UnrealEditor)$" },

    no_initial_focus = true,
})

-- Toasts, drag previews, progress windows: empty title. Float, no anim, no focus steal on open.
-- Not no_focus: the progress window's Cancel button must stay clickable.
hl.window_rule({
    name  = "unreal-helpers",
    match = { class = "^(UnrealEditor)$", title = "^$" },

    float            = true,
    no_initial_focus = true,
    no_anim          = true,
})

-- Splash screen: float, centered, no focus steal.
hl.window_rule({
    name  = "unreal-splash",
    match = { class = "^(UnrealEditor)$", initial_title = "^Unreal Editor - .+$" },

    float            = true,
    center           = true,
    no_initial_focus = true,
})

-- Open the Picture in Picture properly instead of a regular window

hl.window_rule({
    name = "zen-pip",
    match = {
        title = "^(Picture-in-Picture)$",
    },
    float = true,
    pin = true,
    size = "25% 25%",
    move = "100%-w-20 100%-w-20",
    no_initial_focus = true,
    suppress_event = "fullscreen maximize",
})

-- Wispr Flow's pinned status pill: an overlay, never a focus target.
hl.window_rule({
    name  = "wispr-status-no-focus",
    match = { class = "^(wispr-flow)$", title = "^(Status)$" },

    no_focus = true,
})
