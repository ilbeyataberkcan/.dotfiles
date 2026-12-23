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
    readonly property var streams: input ? Audio.recording : Audio.playing
    spacing: 10
    TabHeader { Layout.fillWidth: true; title: "App audio"; model: [{ key: "out", label: "Playing" }, { key: "in", label: "Recording" }, { key: "rules", label: "Rules" }]; current: m.tab; onPicked: k => m.tab = k }
    AudioRules { visible: m.tab === "rules"; Layout.fillWidth: true; Layout.fillHeight: true }
    Item {
        visible: m.tab !== "rules"
        Layout.fillWidth: true
        Layout.fillHeight: true
        Column {
            anchors.centerIn: parent
            visible: m.streams.length === 0
            spacing: 4
            Txt { anchors.horizontalCenter: parent.horizontalCenter; text: m.input ? "Nothing is recording" : "Nothing is playing"; color: Theme.textSecondary }
            Mono { anchors.horizontalCenter: parent.horizontalCenter; text: m.input ? "Default input: " + Audio.name(Audio.source) : "Default output: " + Audio.name(Audio.sink) }
        }
        Scroller {
            id: list
            anchors { fill: parent; rightMargin: -10 }
            spacing: 10
            Repeater {
                model: ScriptModel { values: m.streams }
                Item {
                    id: a
                    required property PwNode modelData
                    readonly property string app: Apps.label(Audio.appName(modelData))
                    readonly property PwNode device: Audio.deviceOf(modelData)
                    readonly property bool muted: modelData.audio?.muted ?? false
                    readonly property real vol: modelData.audio?.volume ?? 0
                    readonly property var problem: Audio.issue(modelData)
                    width: parent.width - 10
                    height: col.implicitHeight
                    ColumnLayout {
                        id: col
                        width: parent.width
                        spacing: 6
                        RowLayout {
                            spacing: 10
                            AppIcon { name: a.app; size: 28; source: Apps.icon(Audio.appName(a.modelData)) || Apps.source(a.modelData.properties["application.icon-name"]) }
                            ColumnLayout {
                                spacing: 0
                                RowLayout {
                                    spacing: 6
                                    Layout.preferredHeight: 18
                                    Txt { text: a.app; weight: Font.DemiBold; Layout.maximumWidth: 360 }
                                    IssueIcon {
                                        issue: a.problem ?? (meter.quietFor >= 3000 ? { warn: false, text: `Open but silent: no sound for ${Math.floor(meter.quietFor / 1000)} s` } : null)
                                    }
                                }
                                Txt { Layout.fillWidth: true; text: a.modelData.properties["media.name"] ?? ""; size: 11; color: Theme.textSecondary }
                            }
                            Btn {
                                id: pick
                                Layout.maximumWidth: 190
                                implicitHeight: 26; pad: 6
                                text: Audio.name(a.device); size: 11
                                trailingIcon: "down"
                                Accessible.name: `Route ${a.app}: ${text}`
                                onClicked: Pop.toggle(pick, picker, { alignRight: true, gap: 4 })
                            }
                        }
                        RowLayout {
                            Layout.leftMargin: 38
                            spacing: 6
                            VolumeSlider { Layout.fillWidth: true; value: a.vol; muted: a.muted; label: a.app + " volume"; wheelLocked: list.scrolling; onMoved: v => Audio.setVolume(a.modelData, v) }
                            Mono { Layout.preferredWidth: 34; horizontalAlignment: Text.AlignRight; text: Math.round(a.vol * 100) + "%" }
                            MuteBtn { muted: a.muted; label: a.app; onClicked: Audio.toggleMute(a.modelData) }
                        }
                        Meter { id: meter; Layout.fillWidth: true; Layout.leftMargin: 38; Layout.rightMargin: 72; node: a.modelData; active: Dash.open; silent: Audio.silent(a.modelData) || (a.device !== null && Audio.silent(a.device)) }
                    }
                    Component {
                        id: picker
                        Menu {
                            checks: true
                            entries: (m.input ? Audio.sources : Audio.sinks).map(d => ({
                                text: [Audio.name(d), Audio.port(d)].filter(s => s).join(" · "), checked: d === a.device, chip: Audio.isVirtual(d) ? "VIRTUAL" : "",
                                run: () => Audio.routeApp(a.modelData, d) }))
                        }
                    }
                }
            }
        }
    }
}
