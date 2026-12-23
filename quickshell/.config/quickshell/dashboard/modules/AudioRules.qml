// Which device each app, or each of its tabs, plays to or records from, whatever the default device is. Audio.qml applies them.
import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components
import qs.services

ColumnLayout {
    id: m
    spacing: 10

    function label(name) { const d = Audio.byName(name); return d ? Audio.name(d) : name + " (missing)" }
    function devices(input, current, pick) {
        return (input ? Audio.sources : Audio.sinks).map(d => ({
            text: [Audio.name(d), Audio.port(d)].filter(s => s).join(" · "), checked: d.name === current, chip: Audio.isVirtual(d) ? "VIRTUAL" : "",
            run: () => pick(d.name) }))
    }
    function iconOf(r) { return Apps.source(r.icon) || [r.app].concat(r.keys ?? []).map(k => Apps.icon(k)).find(s => s) || "" }

    // The app index plus the apps making sound now (games and helpers often have no desktop entry). Searched on each
    // keystroke only: a binding would rebuild the rows whenever any stream changes, dropping the click in progress.
    property var results: [] // [{ app, keys, icon }]
    property var picked: null // one of them
    function search(text) {
        picked = null
        const q = text.trim().toLowerCase()
        if (!q) return results = []
        const out = DesktopEntries.applications.values.filter(e => !e.noDisplay).map(e => ({ app: e.name.replace(/ \(Launcher\)$/, ""), keys: Apps.keysOf(e), icon: e.icon,
            s: Math.max(Apps.score(e.name, q) * 3, Apps.score(e.genericName, q) * 2, ...Apps.keysOf(e).concat(e.keywords).map(k => Apps.score(k, q))) }))
        for (const n of Audio.streams) {
            const keys = Audio.ids(n)
            if (keys[0] && !out.some(o => o.keys.some(k => keys.some(b => Apps.same(k, b)))))
                out.push({ app: keys[0], keys, icon: n.properties["application.icon-name"] ?? "", s: Apps.score(keys[0], q) * 3 })
        }
        results = out.filter(o => o.s >= 60) // 60: scattered letters count in a name, not in keywords
           .sort((a, b) => b.s - a.s || a.app.localeCompare(b.app)).slice(0, 5)
    }
    function pick(o) { picked = o; results = []; app.text = o.app; part.forceActiveFocus() }
    function add(input) {
        const target = input ? Audio.source?.name : Store.fallbackSink || Audio.sink?.name
        if (!picked || !target) return
        const { app: name, keys, icon } = picked, p = part.text.trim().replace(/^https?:\/\/(www\.)?(.*?)\/*$/i, "$2")
        Audio.setRule(Object.assign({ app: name, keys, icon, input, target }, p ? { part: p } : {}))
        picked = null; app.clear(); part.clear()
    }
    // What the picked app is playing or recording now, offered as parts: the site when it is known, else the stream's name.
    readonly property var parts: !picked || part.text ? [] : [...new Set(Audio.streams
        .filter(n => Audio.ids(n).some(a => picked.keys.some(k => Apps.same(k, a))))
        .map(n => (Audio.pages[n.id] ?? "").match(/^https?:\/\/(?:www\.)?([^\/]+)/)?.[1] ?? Audio.title(n)).filter(s => s))].slice(0, 5)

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
            Gather { rule: null }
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
            // An app's narrower rules sit under its own, indented when it has one.
            model: Store.audioRules.slice().sort((a, b) => a.app.localeCompare(b.app) || a.input - b.input || (a.part ?? "").localeCompare(b.part ?? ""))
            RowLayout {
                id: r
                required property var modelData
                readonly property bool nested: !!modelData.part && Store.audioRules.some(o => !o.part && o.app === modelData.app && o.input === modelData.input)
                readonly property string label: [modelData.app, modelData.part].filter(s => s).join(" · ")
                width: parent.width - 10
                spacing: 10
                AppIcon { Layout.leftMargin: r.nested ? 34 : 0; name: r.modelData.app; size: r.nested ? 18 : 24; source: m.iconOf(r.modelData) }
                Row { // the label gives way only when the row is really full
                    Layout.fillWidth: true
                    spacing: 10
                    Txt { text: r.label; weight: r.nested ? Font.Normal : Font.Medium; width: Math.min(Math.ceil(implicitWidth), parent.width - dir.width - 10); anchors.verticalCenter: parent.verticalCenter }
                    Chip { id: dir; text: r.modelData.input ? "INPUT" : "OUTPUT"; anchors.verticalCenter: parent.verticalCenter }
                }
                Gather { rule: r.modelData }
                Btn {
                    id: dest
                    Layout.maximumWidth: 190
                    implicitHeight: 26; pad: 6; size: 11
                    text: m.label(r.modelData.target)
                    trailingIcon: "down"
                    Accessible.name: `${r.label} ${r.modelData.input ? "records from" : "plays to"}: ${text}`
                    onClicked: Pop.toggle(dest, picker, { alignRight: true, gap: 4 })
                    Component {
                        id: picker
                        Menu { checks: true; entries: m.devices(r.modelData.input, r.modelData.target, n => Audio.setRule(Object.assign({}, r.modelData, { target: n }))) }
                    }
                }
                Btn { implicitWidth: 24; pad: 0; iconName: "close"; iconSize: 12; tip: "Remove rule"; Accessible.name: "Remove rule for " + r.label; onClicked: Audio.removeRule(r.modelData) }
            }
        }
    }
    Column {
        Layout.fillWidth: true
        visible: hits.count > 0
        Repeater {
            id: hits
            model: m.picked ? m.parts.map(p => ({ app: p, part: true })) : m.results
            Btn {
                id: hit
                required property var modelData
                kind: "row"
                width: parent.width
                implicitHeight: 30
                text: modelData.app
                onClicked: modelData.part ? part.text = modelData.app : m.pick(modelData)
                contentItem: RowLayout {
                    spacing: 8
                    AppIcon { name: (m.picked ?? hit.modelData).app; size: 18; source: m.iconOf(m.picked ?? hit.modelData) }
                    Txt { Layout.fillWidth: true; text: hit.modelData.app; size: 12 }
                    Txt { visible: !!hit.modelData.part; text: "open now"; size: 11; color: Theme.textSecondary }
                }
            }
        }
    }
    RowLayout {
        spacing: 6
        AppIcon { visible: !!m.picked; name: m.picked?.app ?? ""; size: 24; source: m.picked ? m.iconOf(m.picked) : "" }
        Field { id: app; Layout.fillWidth: true; placeholderText: "Search apps"; onTextEdited: m.search(text); onAccepted: if (m.results.length) m.pick(m.results[0]) }
        Field { id: part; Layout.fillWidth: true; enabled: !!m.picked; opacity: enabled ? 1 : Theme.disabledOpacity; placeholderText: "Only this URL or title (optional)"; onAccepted: m.add(false) }
        Btn { kind: "filled"; implicitHeight: 32; text: "Add output"; enabled: !!m.picked; onClicked: m.add(false) }
        Btn { kind: "filled"; implicitHeight: 32; text: "Add input"; enabled: !!m.picked; onClicked: m.add(true) }
    }

    // Shown while open streams the rule decides are on another device.
    component Gather: Btn {
        property var rule
        readonly property int count: Audio.strays(rule).length
        visible: count > 0
        kind: "filled"; implicitHeight: 26; pad: 8; size: 11
        text: `Move ${count} open`
        tip: "Editing a rule leaves open streams where they are. This moves the ones it decides; narrower rules keep theirs."
        onClicked: Audio.gather(rule)
    }
}
