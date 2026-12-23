// Which device each app plays to or records from, whatever the default device is. Audio.qml applies the rules.
import QtQuick
import QtQuick.Layouts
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
    function add(input) {
        const target = input ? Audio.source?.name : Store.fallbackSink || Audio.sink?.name
        if (app.text.trim() && target) { Audio.setRule(app.text, input, target); app.clear() }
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
                Btn { implicitWidth: 24; pad: 0; iconName: "close"; iconSize: 12; tip: "Remove rule"; Accessible.name: "Remove rule for " + Apps.label(r.modelData.app); onClicked: Audio.removeRule(r.modelData) }
            }
        }
    }
    RowLayout {
        spacing: 6
        Field { id: app; Layout.fillWidth: true; placeholderText: "App name or binary, e.g. spotify, Discord, vlc"; onAccepted: m.add(false) }
        Btn { kind: "filled"; implicitHeight: 32; text: "Add output"; enabled: !!app.text.trim(); onClicked: m.add(false) }
        Btn { kind: "filled"; implicitHeight: 32; text: "Add input"; enabled: !!app.text.trim(); onClicked: m.add(true) }
    }
}
