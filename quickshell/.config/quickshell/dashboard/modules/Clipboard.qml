import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components
import qs.services

import Quickshell.Io

Item {
    id: m
    function history() { query = ""; wiping = false; Pop.toggle(m, popup, { above: true, alignRight: true, gap: 10, surface: true }) }
    readonly property bool opened: Pop.anchor === m && Pop.pinned
    property string query
    property bool wiping: false
    readonly property var matches: Clip.items.filter(i => !query || i.text.toLowerCase().includes(query.toLowerCase()))
    // While paused, the newest item may not be what's on the clipboard.
    readonly property string next: Clip.paused ? "" : Clip.items[0]?.id ?? ""

    RowLayout {
        anchors { fill: parent; leftMargin: 10; rightMargin: 8 }
        spacing: 10
        Btn {
            implicitHeight: 42
            implicitWidth: label.implicitWidth + 20
            Accessible.name: "Open clipboard history"
            onClicked: m.history()
            contentItem: Item { SectionLabel { id: label; anchors.centerIn: parent; text: "Clipboard"; color: Clip.paused ? Theme.warning : Theme.textSecondary } }
        }
        Row {
            id: grid
            Layout.fillWidth: true
            spacing: 4
            Repeater {
                model: 3
                Btn {
                    id: b
                    required property int index
                    readonly property var c: Clip.items[index] ?? null
                    kind: "row"
                    fill: c && c.id === m.next ? Theme.accentRow : Theme.clear
                    visible: c !== null
                    width: (grid.width - 8) / 3
                    implicitHeight: 42
                    tip: c ? c.text.slice(0, 300) : ""
                    onClicked: Clip.use(c)
                    contentItem: RowLayout {
                        spacing: 6
                        Item { Layout.preferredWidth: 2 }
                        Thumb { item: b.c; implicitWidth: b.c?.image ? 20 : 12; implicitHeight: b.c?.image ? 14 : 12 }
                        Mono { Layout.fillWidth: true; text: Clip.copied && Clip.copied === b.c?.id ? "Copied" : b.c?.text.replace(/\s+/g, " ") ?? ""; size: 12; color: Theme.text }
                        Item { Layout.preferredWidth: 2 }
                    }
                }
            }
        }
        Btn { kind: "inset"; implicitWidth: 32; implicitHeight: 32; pad: 0; iconName: m.opened ? "down" : "up"; Accessible.name: "Clipboard history"; onClicked: m.history() }
    }

    component Thumb: Rectangle { // image preview or colour swatch
        id: thumb
        property var item
        visible: !!item && (item.image || !!item.color)
        radius: 3
        color: item?.color || Theme.inset
        clip: true
        Process {
            running: !!thumb.item?.image && Dash.open
            command: ["sh", "-c", `umask 077; mkdir -p "$2"; [ -s "$2/$1" ] || printf '%s\\t' "$1" | cliphist decode > "$2/$1"`, "thumb", thumb.item?.id ?? "", Clip.thumbs]
            onExited: code => { if (code === 0 && thumb.item?.image) pic.source = "file://" + Clip.thumbs + "/" + thumb.item.id }
        }
        Image { id: pic; anchors.fill: parent; visible: !!thumb.item?.image; sourceSize { width: 64; height: 64 } fillMode: Image.PreserveAspectCrop; asynchronous: true }
    }

    Component {
        id: popup
        Column {
            id: box
            width: 420
            padding: 14
            spacing: 10
            RowLayout {
                width: 392
                spacing: 8
                SectionLabel { Layout.fillWidth: true; text: "Clipboard" }
                Mono { text: Clip.paused ? "Paused" : "Recording"; color: Clip.paused ? Theme.warning : Theme.textSecondary }
                Toggle { on: !Clip.paused; label: "Record clipboard history"; onClicked: Clip.setPaused(!Clip.paused) }
                Btn { text: m.wiping ? "Clear all?" : "Clear"; size: 11; pad: 6; fg: m.wiping ? Theme.warning : lit ? Theme.text : Theme.textSecondary; enabled: Clip.items.length > 0
                    onClicked: { if (m.wiping) Clip.wipe(); m.wiping = !m.wiping } }
            }
            Rectangle {
                visible: Clip.paused
                width: 392; height: 40; radius: Theme.radius
                color: Theme.warningTint
                Txt { x: 10; anchors.verticalCenter: parent.verticalCenter; text: "Paused. New copies aren't being saved."; size: 12; color: Theme.warning }
                Btn { anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter } pad: 8; text: "Resume"; fg: Theme.warning; onClicked: Clip.setPaused(false) }
            }
            Field {
                id: search
                width: 392
                leftPadding: 32
                placeholderText: "Search"
                Accessible.name: "Search clipboard"
                onTextChanged: m.query = text
                Component.onCompleted: forceActiveFocus()
                Icon { x: 10; anchors.verticalCenter: parent.verticalCenter; name: "search" }
            }
            Txt { visible: m.matches.length === 0; width: 392; height: 60; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; text: m.query ? "No matches" : "Nothing copied yet"; color: Theme.textSecondary }
            ListView {
                width: 392
                height: Math.min(contentHeight, 480 - 150 - (Clip.paused ? 50 : 0))
                visible: count > 0
                clip: true
                spacing: 2
                boundsBehavior: Flickable.StopAtBounds
                model: ScriptModel { values: m.matches; objectProp: "id" }
                delegate: Btn {
                    id: r
                    required property var modelData
                    readonly property string badge: Clip.copied === modelData.id ? "COPIED" : m.next === modelData.id ? "PASTES NEXT" : ""
                    kind: "row"
                    fill: badge ? Theme.accentRow : Theme.clear
                    width: ListView.view.width
                    implicitHeight: 34
                    Accessible.name: "Copy " + modelData.text.slice(0, 80)
                    onClicked: Clip.use(modelData)
                    Keys.onDeletePressed: Clip.remove(modelData)
                    contentItem: RowLayout {
                        spacing: 10
                        Item { Layout.preferredWidth: 0 }
                        Thumb { item: r.modelData; implicitWidth: r.modelData.image ? 32 : 14; implicitHeight: r.modelData.image ? 20 : 14 }
                        Mono { Layout.fillWidth: true; text: r.modelData.text.replace(/\s+/g, " "); size: 12; color: Theme.text }
                        Item {
                            implicitWidth: Math.max(24, chip.visible ? chip.implicitWidth : when.implicitWidth)
                            implicitHeight: 24
                            Chip { id: chip; anchors { right: parent.right; verticalCenter: parent.verticalCenter } visible: !!r.badge; text: r.badge; accent: true; opacity: r.hovered ? 0 : 1 }
                            Mono { id: when; anchors { right: parent.right; verticalCenter: parent.verticalCenter } visible: !r.badge && r.modelData.time > 0; text: Fmt.clock(r.modelData.time); size: Theme.micro; opacity: r.hovered ? 0 : 1 }
                            Btn { anchors.right: parent.right; implicitWidth: 24; pad: 0; visible: r.hovered || hovered; focusPolicy: Qt.NoFocus; iconName: "close"; iconSize: 12; Accessible.name: "Delete"; onClicked: Clip.remove(r.modelData) }
                        }
                        Item { Layout.preferredWidth: 0 }
                    }
                }
            }
            Txt { text: "Items a password manager marks sensitive are never saved."; size: 11; color: Theme.textSecondary }
        }
    }
}
