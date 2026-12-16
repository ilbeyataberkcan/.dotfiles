-- Blur whatever sits behind the Quickshell dashboard (namespace set in quickshell/dashboard/shell.qml).
hl.layer_rule({
    name  = "qs-dashboard-blur",
    match = { namespace = "^qs-dashboard$" },

    blur = true,
})

-- Same for the Quickshell app launcher (quickshell/launcher/shell.qml).
hl.layer_rule({
    name  = "qs-launcher-blur",
    match = { namespace = "^qs-launcher$" },

    blur = true,
})
