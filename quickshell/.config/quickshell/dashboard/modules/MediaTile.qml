import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components
import qs.services

import Quickshell.Widgets

ColumnLayout {
    id: m
    spacing: 10
    readonly property int count: Media.cards.length
    RowLayout {
        Layout.preferredHeight: 24
        spacing: 6
        SectionLabel { Layout.fillWidth: true; text: m.count === 0 ? "Media" : `Media · ${m.count} ${m.count === 1 ? "source" : "sources"}` }
        Mono { visible: m.count > 1; text: "recent focus first"; size: Theme.micro }
        Btn { implicitWidth: 24; pad: 0; iconName: "left"; iconSize: 12; visible: list.contentWidth > list.width; enabled: !list.atXBeginning; Accessible.name: "Scroll left"; onClicked: list.by(-1) }
        Btn { implicitWidth: 24; pad: 0; iconName: "right"; iconSize: 12; visible: list.contentWidth > list.width; enabled: !list.atXEnd; Accessible.name: "Scroll right"; onClicked: list.by(1) }
    }
    Item {
        Layout.fillWidth: true
        Layout.preferredHeight: 150
        Txt { anchors.centerIn: parent; visible: m.count === 0 && !Media.ghost; text: "Nothing playing"; color: Theme.textSecondary }
        ListView {
            id: list
            function by(d) { scroll.to = Math.max(0, Math.min(contentWidth - width, Math.round(contentX / 310 + d) * 310)); scroll.restart() }
            anchors { fill: parent; leftMargin: -14; rightMargin: -14 }
            leftMargin: 14; rightMargin: 14
            orientation: ListView.Horizontal
            spacing: 10
            clip: true
            snapMode: ListView.SnapToItem
            boundsBehavior: Flickable.StopAtBounds
            NumberAnimation { id: scroll; target: list; property: "contentX"; duration: Theme.decay; easing.type: Easing.OutCubic }
            model: ScriptModel { values: Media.ghost ? [...Media.cards, "ghost"] : Media.cards }
            delegate: Loader {
                required property var modelData
                sourceComponent: modelData === "ghost" ? ghost : live
                Component { id: live; Card {
                    readonly property var p: modelData
                    readonly property var deck: Media.decks[p.dbusName] ?? null
                    app: Media.app(p)
                    title: p.trackTitle || "Unknown title"
                    subtitle: [p.trackArtist, p.trackAlbum].filter(s => s).join(" · ")
                    art: p.trackArtUrl
                    glyph: Apps.same(p.identity, "spotify") ? "note" : "video"
                    playing: p.isPlaying
                    issue: { const i = Audio.issue(Media.stream(p)); return i?.warn && p.isPlaying ? i : null }
                    length: deck?.length ?? 0; position: Math.min(deck?.position ?? 0, length)
                    canSeek: p.canSeek; canPrevious: p.canGoPrevious; canNext: p.canGoNext; canToggle: p.canTogglePlaying
                    onSeek: s => deck?.seek(s)
                    onPrevious: p.previous()
                    onNext: p.next()
                    onToggle: p.togglePlaying()
                } }
                Component { id: ghost; Card {
                    app: Media.resumeState === "starting" ? "Spotify · starting…" : Media.resumeState === "failed" ? "Spotify · didn't start" : "Spotify · last played"
                    title: Store.lastTrack?.title ?? ""
                    subtitle: [Store.lastTrack?.artist, Store.lastTrack?.album].filter(s => s).join(" · ")
                    art: Store.lastTrack?.art ?? ""
                    glyph: "note"
                    canToggle: Media.resumeState !== "starting"
                    onToggle: Media.resume()
                } }
            }
        }
    }
    component Skip: Btn {
        required property Card media
        required property int by
        anchors.verticalCenter: parent?.verticalCenter
        implicitWidth: 34; implicitHeight: 30; pad: 0
        text: by < 0 ? "−10" : "+10"; family: Theme.mono; fg: enabled ? Theme.text : Theme.textSecondary
        enabled: media.canSeek && media.length > 0
        Accessible.name: `${by < 0 ? "Back" : "Forward"} ${Math.abs(by)} seconds`
        onClicked: media.seek(media.position + by)
    }
    component Card: Rectangle {
        id: card
        property string app; property string title; property string subtitle; property string art; property string glyph
        property bool playing; property var issue: null
        property real position; property real length
        property bool canSeek; property bool canPrevious; property bool canNext; property bool canToggle
        signal seek(real s); signal previous; signal next; signal toggle
        width: 300; height: 150; radius: Theme.radiusLarge
        color: Theme.card
        ColumnLayout {
            anchors { fill: parent; margins: 12 }
            spacing: 10
            RowLayout {
                spacing: 12
                ClippingRectangle {
                    implicitWidth: 56; implicitHeight: 56; radius: Theme.radius
                    color: Theme.cover(Apps.hue(card.app))
                    Icon { anchors.centerIn: parent; visible: cover.status !== Image.Ready; name: card.glyph; size: 22; stroke: 1.6; color: Qt.rgba(241 / 255, 241 / 255, 245 / 255, 0.55) }
                    Image { id: cover; anchors.fill: parent; source: card.art; sourceSize { width: 112; height: 112 } fillMode: Image.PreserveAspectCrop; asynchronous: true }
                }
                ColumnLayout {
                    spacing: 1
                    RowLayout {
                        spacing: 6
                        Layout.preferredHeight: 18
                        Mono { text: card.app; size: Theme.micro; Layout.maximumWidth: 140 }
                        IssueIcon { issue: card.issue; popWidth: 276 }
                        Chip { visible: card.playing; text: "PLAYING"; accent: true }
                    }
                    Txt { Layout.fillWidth: true; text: card.title; size: 14; weight: Font.DemiBold }
                    Txt { Layout.fillWidth: true; text: card.subtitle; size: 12; color: Theme.textSecondary }
                }
            }
            RowLayout {
                spacing: 8
                Mono { Layout.preferredWidth: card.length >= 3600 ? 46 : 34; text: card.length ? Fmt.time(card.position) : ""; size: Theme.micro }
                SeekBar { Layout.fillWidth: true; position: card.position; length: card.length; enabled: card.canSeek && card.length > 0; label: `Position in ${card.title}`; onSeek: s => card.seek(s) }
                Mono { Layout.preferredWidth: card.length >= 3600 ? 46 : 34; horizontalAlignment: Text.AlignRight; text: card.length ? Fmt.time(card.length) : ""; size: Theme.micro }
            }
            Row {
                Layout.alignment: Qt.AlignHCenter
                spacing: 10
                Btn { anchors.verticalCenter: parent.verticalCenter; implicitWidth: 30; implicitHeight: 30; pad: 0; iconName: "previous"; enabled: card.canPrevious; Accessible.name: "Previous"; onClicked: card.previous() }
                Skip { media: card; by: -10 }
                Btn { kind: "primary"; implicitWidth: 36; implicitHeight: 36; pad: 0; radius: Theme.radiusPlay; iconName: card.playing ? "pause" : "play"; iconSize: 13; enabled: card.canToggle; Accessible.name: (card.playing ? "Pause " : "Play ") + card.title; onClicked: card.toggle() }
                Skip { media: card; by: 10 }
                Btn { anchors.verticalCenter: parent.verticalCenter; implicitWidth: 30; implicitHeight: 30; pad: 0; iconName: "next"; enabled: card.canNext; Accessible.name: "Next"; onClicked: card.next() }
            }
        }
    }
}
