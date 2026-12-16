// The notification daemon. A popup timing out only hides it; the notification waits in the dashboard until dismissed.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Notifications

Singleton {
    id: notifs
    readonly property int keep: 100 // oldest are dropped beyond this
    readonly property var list: server.trackedNotifications.values
    property var popups: []
    property var times: ({}) // id -> arrival, ms

    readonly property var groups: { // newest first, one group per app
        const by = new Map()
        for (const n of [...list].reverse()) {
            const app = n.appName || "Other"
            if (!by.has(app)) by.set(app, [])
            by.get(app).push(n)
        }
        return [...by].map(([app, items]) => ({ app, items }))
    }

    function critical(n) { return n?.urgency === NotificationUrgency.Critical }
    function time(n) { return times[n?.id] ?? Date.now() }
    function hide(n) { // the popup is done
        popups = popups.filter(p => p !== n)
        if (n?.transient) n.expire()
    }
    function clear(items) { for (const n of [...items]) n.dismiss() }

    // --- opening ---
    // Hyprland's focus_on_activate is off, so an app that raises itself is only marked urgent. The window is focused
    // from here instead, and only ever because the user clicked or swiped.
    function sender(n) { return { pid: Number(n?.hints["sender-pid"] ?? 0), names: [n?.desktopEntry, n?.appName].filter(s => s) } }
    function windows(who) {
        return Hyprland.toplevels.values.filter(t => {
            const w = t.lastIpcObject
            return w && (w.pid && w.pid === who.pid || who.names.some(name => Apps.same(w.class, name)))
        })
    }
    function canOpen(n) { return !!n && (defaultAction(n) !== null || windows(sender(n)).length > 0) }
    function open(n) { act(n, defaultAction(n), false) }
    function invoke(n, action) { act(n, action, true) }
    function act(n, action, onlyIfAsked) {
        jump.who = sender(n)
        jump.onlyIfAsked = onlyIfAsked // a button like "Reply later" shouldn't move you unless the app asks to
        Dash.close()
        action?.invoke()
        if (n.resident) hide(n)
        else if (n.tracked) n.dismiss()
        Hyprland.refreshToplevels()
        jump.restart()
    }
    Timer {
        id: jump
        property var who
        property bool onlyIfAsked
        interval: 150 // the app marks the right one of its windows urgent first
        onTriggered: {
            const all = notifs.windows(who)
            const w = all.find(t => t.urgent) ?? (onlyIfAsked ? null : all.sort((a, b) => a.lastIpcObject.focusHistoryID - b.lastIpcObject.focusHistoryID)[0])
            if (w) Hyprland.dispatch(`hl.dsp.focus({ window = "address:0x${w.address}" })`)
        }
    }
    function buttons(n) { return (n?.actions ?? []).filter(a => a.identifier !== "default") }
    function defaultAction(n) { return (n?.actions ?? []).find(a => a.identifier === "default") ?? null }
    function icon(n) { return Apps.source(n?.image) || Apps.source(n?.appIcon) || Apps.icon(n?.desktopEntry || n?.appName) }
    // Only simple inline markup survives, so a body can't load remote images or hide links.
    function body(n) { return (n?.body ?? "").replace(/<(?!\/?(b|i|u|br)\s*\/?>)[^>]*>/gi, "").replace(/\n/g, "<br>") }

    Connections { target: Dash; function onOpenChanged() { if (Dash.open) for (const n of [...notifs.popups]) notifs.hide(n) } }

    NotificationServer {
        id: server
        keepOnReload: true
        actionsSupported: true
        bodySupported: true
        bodyMarkupSupported: true
        imageSupported: true
        persistenceSupported: true
        onNotification: n => {
            n.tracked = true
            Hyprland.refreshToplevels() // canOpen() needs the class of windows opened since
            notifs.times[n.id] = Date.now()
            n.closed.connect(() => { notifs.popups = notifs.popups.filter(p => p && p !== n); delete notifs.times[n.id] })
            if (!n.lastGeneration && !Dash.open && (!Store.dnd || notifs.critical(n))) notifs.popups = [...notifs.popups.filter(p => p !== n), n]
            else if (n.transient && !n.lastGeneration) n.expire()
            if (notifs.list.length > notifs.keep) notifs.list[0].dismiss()
        }
    }
}
