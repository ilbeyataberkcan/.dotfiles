// Which device each app plays to or records from, whatever the default device is. Audio.qml applies the rules.
import QtQuick
import QtQuick.Layouts
import qs
import qs.components
import qs.services
import Quickshell

ColumnLayout {
    id: m
    spacing: 10

    function label(name) { const d = Audio.byName(name); return d ? Audio.name(d) : name + " (missing)" }
    function devices(input, current, pick) {
        return (input ? Audio.sources : Audio.sinks).map(d => ({
            text: [Audio.name(d), Audio.port(d)].filter(s => s).join(" · "), checked: d.name === current, chip: Audio.isVirtual(d) ? "VIRTUAL" : "",
            run: () => pick(d.name) }))
    }
    // Search the app index and the apps making sound now (games and helpers often have no desktop entry).
    property var picked: null // { app, keys? } chosen from the results
    readonly property var results: {
        const q = app.text.trim().toLowerCase()
        if (!q || picked) return []
        const out = DesktopEntries.applications.values.filter(e => !e.noDisplay)
            .map(e => ({ app: e.name, keys: Apps.keysOf(e), icon: e.icon, s: Math.max(Apps.score(e.name, q) * 3, Apps.score(e.genericName, q) * 2, ...Apps.keysOf(e).concat(e.keywords).map(k => Apps.score(k, q))) }))
        for (const n of Audio.streams) {
            const a = n.properties["application.name"] || n.properties["application.process.binary"]
            if (a && !out.some(o => o.app === a)) out.push({ app: a, keys: Audio.ids(n), icon: n.properties["application.icon-name"], s: Apps.score(a, q) * 3 + 1 })
        }
        return out.filter(o => o.s > 0).sort((a, b) => b.s - a.s || a.app.localeCompare(b.app)).slice(0, 5)
    }
    function add(input) {
        const target = input ? Audio.source?.name : Store.fallbackSink || Audio.sink?.name
        const p = picked ?? results[0] ?? { app: app.text }
        if (p.app.trim() && target) { Audio.setRule(p.app, input, target, p.keys); picked = null; app.clear() }
    }

    Scroller {
        id: list
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.rightMargin: -10
        spacing: 4
        RowLayout {
            width: parent.width - 10
            spacing: 10
            Txt { text: "Everything else"; weight: Font.DemiBold }
            Txt { Layout.fillWidth: true; text: "apps with no rule and no device of their own"; size: 11; color: Theme.textSecondary }
            Btn {
                id: rest
                Layout.maximumWidth: 190
                implicitHeight: 26; pad: 6; size: 11
                text: Store.fallbackSink ? m.label(Store.fallbackSink) : "Default output"
                trailingIcon: "down"
                Accessible.name: "Apps without a rule: " + text
                onClicked: Pop.toggle(rest, restMenu, { alignRight: true, gap: 4 })
                Component {
                    id: restMenu
                    Menu { checks: true; entries: [{ text: "Follow the default output", checked: !Store.fallbackSink, run: () => { Store.fallbackSink = "" } }, { separator: true }].concat(m.devices(false, Store.fallbackSink, n => { Store.fallbackSink = n })) }
                }
            }
        }
        Repeater {
            model: Store.audioRules
            RowLayout {
                id: r
                required property var modelData
                required property int index
                width: parent.width - 10
                spacing: 10
                AppIcon { name: Apps.label(r.modelData.app); size: 24; source: Apps.icon(r.modelData.app) }
                Txt { text: Apps.label(r.modelData.app); weight: Font.Medium; Layout.maximumWidth: 220 }
                Chip { text: r.modelData.input ? "INPUT" : "OUTPUT" }
                Item { Layout.fillWidth: true }
                Btn {
                    id: pick
                    Layout.maximumWidth: 190
                    implicitHeight: 26; pad: 6; size: 11
                    text: m.label(r.modelData.target)
                    trailingIcon: "down"
                    Accessible.name: `${Apps.label(r.modelData.app)} ${r.modelData.input ? "records from" : "plays to"}: ${text}`
                    onClicked: Pop.toggle(pick, picker, { alignRight: true, gap: 4 })
                    Component {
                        id: picker
                        Menu { checks: true; entries: m.devices(r.modelData.input, r.modelData.target, n => Audio.setRule(r.modelData.app, r.modelData.input, n)) }
                    }
                }
                Btn { implicitWidth: 24; pad: 0; iconName: "close"; iconSize: 12; tip: "Remove rule"; Accessible.name: "Remove rule for " + Apps.label(r.modelData.app); onClicked: Audio.removeRule(r.index) }
            }
        }
    }
    Column {
        Layout.fillWidth: true
        visible: m.results.length > 0
        Repeater {
            model: m.results
            Btn {
                id: hit
                required property var modelData
                kind: "row"
                width: parent.width
                implicitHeight: 30
                text: modelData.app
                onClicked: { m.picked = modelData; app.text = modelData.app; app.forceActiveFocus() }
                contentItem: RowLayout {
                    spacing: 8
                    AppIcon { name: hit.modelData.app; size: 18; source: Apps.source(hit.modelData.icon) || Apps.icon(hit.modelData.app) }
                    Txt { Layout.fillWidth: true; text: hit.modelData.app; size: 12 }
                }
            }
        }
    }
    RowLayout {
        spacing: 6
        Field { id: app; Layout.fillWidth: true; placeholderText: "Search apps, e.g. spotify, discord, zen"; onTextEdited: m.picked = null; onAccepted: m.add(false) }
        Btn { kind: "filled"; implicitHeight: 32; text: "Add output"; enabled: !!app.text.trim(); onClicked: m.add(false) }
        Btn { kind: "filled"; implicitHeight: 32; text: "Add input"; enabled: !!app.text.trim(); onClicked: m.add(true) }
    }
}
