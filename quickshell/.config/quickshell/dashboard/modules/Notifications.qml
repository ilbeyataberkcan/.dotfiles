import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components
import qs.services

ColumnLayout {
    id: m
    property var expanded: ({})
    spacing: 10
    RowLayout {
        spacing: 8
        SectionLabel { Layout.fillWidth: true; text: "Notifications · " + Notifs.list.length }
        Icon { name: "moon"; size: 13 }
        Txt { text: "Do not disturb"; size: 11; color: Theme.textSecondary }
        Toggle { on: Store.dnd; label: "Do not disturb"; onClicked: Store.dnd = !Store.dnd }
        Btn { text: "Clear all"; size: 11; pad: 6; enabled: Notifs.list.length > 0; onClicked: Notifs.clear(Notifs.list) }
    }
    Txt { visible: Store.dnd; text: "Popups are held. Critical ones still show."; size: 11; color: Theme.textSecondary }
    Item {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Txt { anchors.centerIn: parent; visible: Notifs.list.length === 0; text: "No notifications"; color: Theme.textSecondary }
        Scroller {
            anchors { fill: parent; rightMargin: -8 }
            spacing: 8
            Repeater {
                model: ScriptModel { values: Notifs.groups; objectProp: "app" }
                Rectangle { // one card per app: its name on top, its notifications inside
                    id: g
                    required property var modelData
                    readonly property bool open: m.expanded[modelData.app] ?? false
                    readonly property bool single: modelData.items.length === 1
                    property real soloDx: 0 // a lone notification takes its card along
                    width: parent.width - 8
                    height: body.height
                    x: all.dx + soloDx
                    opacity: all.fade * (1 - Math.min(1, Math.abs(soloDx) / width) * 0.85)
                    radius: Theme.radiusLarge
                    color: Theme.card
                    Swipe { id: all; surface: head; canOpen: true; onDismissed: Notifs.clear(g.modelData.items); onOpened: Notifs.clear(g.modelData.items) }
                    Column {
                        id: body
                        width: parent.width
                        bottomPadding: 6
                        spacing: 2
                        Item { // dragging it discards the whole card, either way, and never opens anything
                            id: head
                            width: parent.width
                            height: 34
                            HoverHandler { cursorShape: Qt.OpenHandCursor }
                            RowLayout {
                                anchors { fill: parent; leftMargin: 10; rightMargin: 6 }
                                spacing: 8
                                AppIcon { name: g.modelData.app; size: 18; source: Notifs.icon(g.modelData.items[0]) }
                                Mono { Layout.fillWidth: true; text: g.modelData.app; color: Theme.text }
                                Btn { implicitHeight: 22; pad: 6; text: "Clear"; size: 10; Accessible.name: "Clear " + g.modelData.app; onClicked: Notifs.clear(g.modelData.items) }
                            }
                        }
                        Repeater {
                            model: ScriptModel { values: g.open ? g.modelData.items : g.modelData.items.slice(0, 1) }
                            Item {
                                id: n
                                required property var modelData
                                readonly property bool critical: Notifs.critical(modelData)
                                readonly property var buttons: Notifs.buttons(modelData)
                                readonly property bool canOpen: Notifs.canOpen(modelData)
                                x: 6
                                width: parent.width - 12
                                height: face.height
                                Binding { target: g; property: "soloDx"; value: swipe.dx; when: g.single }
                                Swipe {
                                    id: swipe
                                    surface: face
                                    canOpen: n.canOpen
                                    onDismissed: n.modelData?.dismiss()
                                    onOpened: if (n.modelData) Notifs.open(n.modelData)
                                }
                                Rectangle {
                                    id: face
                                    x: g.single ? 0 : swipe.dx
                                    opacity: g.single ? 1 : swipe.fade
                                    width: parent.width
                                    height: content.implicitHeight + 16
                                    radius: Theme.radius
                                    color: n.critical ? Theme.warningTint : hover.hovered && n.canOpen ? Theme.dialogHover : Theme.cardItem
                                    HoverHandler { id: hover; cursorShape: n.canOpen ? Qt.PointingHandCursor : Qt.ArrowCursor }
                                    TapHandler { enabled: n.canOpen && !swipe.leaving; onTapped: Notifs.open(n.modelData) }
                                    Column {
                                        id: content
                                        x: 10; y: 8
                                        width: parent.width - 20
                                        spacing: 2
                                        RowLayout {
                                            width: parent.width
                                            spacing: 8
                                            Txt { Layout.fillWidth: true; text: n.modelData?.summary ?? ""; weight: Font.DemiBold; color: n.critical ? Theme.warning : Theme.text }
                                            Mono { text: n.modelData ? Fmt.clock(Notifs.time(n.modelData)) : ""; size: Theme.micro; opacity: hover.hovered ? 0 : 1; Behavior on opacity { NumberAnimation { duration: Theme.medium } } }
                                        }
                                        Txt { width: parent.width; visible: !!text; text: Notifs.body(n.modelData); textFormat: Text.StyledText; size: 12; color: Theme.textSecondary; wrapMode: Text.Wrap; maximumLineCount: 6; lineHeight: 16; lineHeightMode: Text.FixedHeight }
                                        Flow {
                                            width: parent.width
                                            visible: n.buttons.length > 0
                                            topPadding: 6
                                            spacing: 6
                                            Repeater {
                                                model: n.buttons
                                                Btn { required property var modelData; kind: "inset"; fill: Theme.surface; fg: Theme.text; size: 11; text: modelData.text; width: Math.min(implicitWidth, 200); onClicked: Notifs.invoke(n.modelData, modelData) }
                                            }
                                        }
                                    }
                                    Btn { anchors { right: parent.right; top: parent.top; margins: 4 } implicitWidth: 22; implicitHeight: 22; pad: 0; iconName: "close"; iconSize: 11; opacity: hover.hovered || visualFocus ? 1 : 0; Accessible.name: "Dismiss"; onClicked: n.modelData.dismiss(); Behavior on opacity { NumberAnimation { duration: Theme.medium } } }
                                }
                            }
                        }
                        Btn {
                            x: 6
                            visible: !g.single
                            implicitHeight: 22; pad: 8; size: 11
                            text: g.open ? "Show less" : `${g.modelData.items.length - 1} more from ${g.modelData.app}`
                            onClicked: m.expanded = Object.assign({}, m.expanded, { [g.modelData.app]: !g.open })
                        }
                    }
                }
            }
        }
    }
}
