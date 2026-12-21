import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components
import qs.services

import Quickshell.Services.Pipewire

ColumnLayout {
    id: m
    property string tab: "out"
    readonly property bool input: tab === "in"
    spacing: 10
    TabHeader { Layout.fillWidth: true; title: "Devices"; model: [{ key: "out", label: "Output" }, { key: "sinks", label: "Sinks" }, { key: "in", label: "Input" }]; current: m.tab; onPicked: k => m.tab = k }
    Scroller {
        id: list
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.rightMargin: -10
        spacing: 4
        Repeater {
            model: ScriptModel { values: m.input ? Audio.sources : Audio.sinks.filter(n => Audio.isVirtual(n) === (m.tab === "sinks")) }
            Column {
                id: d
                required property PwNode modelData
                readonly property string label: Audio.name(modelData)
                readonly property bool isVirtual: Audio.isVirtual(modelData)
                readonly property bool isDefault: modelData === (m.input ? Audio.source : Audio.sink)
                readonly property bool muted: modelData.audio?.muted ?? false
                readonly property real vol: modelData.audio?.volume ?? 0
                width: parent.width - 10
                topPadding: 4; bottomPadding: 4
                spacing: 4
                RowLayout {
                    width: parent.width
                    spacing: 6
                    Btn {
                        id: dot
                        readonly property bool allowed: m.input || !d.isVirtual
                        implicitWidth: 24; pad: 0
                        opacity: 1
                        enabled: allowed && !d.isDefault
                        tip: "Make default"
                        Accessible.name: `${d.label}: ${d.isDefault ? "default" : allowed ? "make default" : "virtual, can't be the default"}`
                        onClicked: Audio.makeDefault(d.modelData)
                        HoverHandler { id: no; enabled: !dot.allowed; onHoveredChanged: hovered ? Pop.hint(dot, "Virtual sink: can't be the default") : Pop.leave(dot) }
                        contentItem: Item { Rectangle { anchors.centerIn: parent; width: d.isDefault ? 10 : 8; height: width; radius: width / 2; color: d.isDefault ? Theme.accent : dot.allowed ? Theme.textMuted : Theme.inset } }
                    }
                    Txt { text: d.label; weight: Font.Medium; color: d.muted ? Theme.textSecondary : Theme.text; Layout.maximumWidth: 300 }
                    Txt { text: Audio.port(d.modelData); size: 12; color: Theme.textSecondary; Layout.maximumWidth: 160 }
                    Chip { visible: d.isVirtual && m.tab !== "sinks"; text: "VIRTUAL" } // every row on Sinks is virtual
                    Chip { visible: d.isDefault; text: "DEFAULT"; accent: true }
                    Item { Layout.fillWidth: true }
                    Mono { Layout.preferredWidth: 34; horizontalAlignment: Text.AlignRight; text: Math.round(d.vol * 100) + "%" }
                    MuteBtn { muted: d.muted; label: d.label; onClicked: Audio.toggleMute(d.modelData) }
                }
                VolumeSlider { x: 30; width: parent.width - 62; value: d.vol; muted: d.muted; label: d.label + " volume"; wheelLocked: list.scrolling; onMoved: v => Audio.setVolume(d.modelData, v) }
                Meter { x: 30; width: parent.width - 62; node: d.modelData; active: Dash.open; silent: Audio.silent(d.modelData) }
            }
        }
    }
}
