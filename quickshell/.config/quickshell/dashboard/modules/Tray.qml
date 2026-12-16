import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components
import qs.services

import Quickshell.Services.SystemTray
import Quickshell.Widgets

Item {
    id: m
    implicitWidth: row.implicitWidth + 26
    Row {
        id: row
        x: 16
        anchors.verticalCenter: parent.verticalCenter
        spacing: 12
        SectionLabel { anchors.verticalCenter: parent.verticalCenter; text: "Background" }
        Mono { visible: SystemTray.items.values.length === 0; anchors.verticalCenter: parent.verticalCenter; text: "Nothing running" }
        Row {
            spacing: 2
            Repeater {
                model: SystemTray.items
                Btn {
                    id: t
                    required property var modelData
                    readonly property string app: modelData.tooltipTitle || modelData.title || modelData.id
                    implicitWidth: 38; implicitHeight: 38
                    tip: Apps.label(app) + (modelData.tooltipDescription ? " · " + modelData.tooltipDescription : app === "Bitwarden" && Vault.known ? (Vault.locked ? " · locked" : " · unlocked") : "")
                    function menu() { if (modelData.hasMenu) Pop.toggle(t, trayMenu, { above: true, gap: 17 }) }
                    onClicked: if (modelData.onlyMenu) menu(); else { Dash.close(); modelData.activate() }
                    Keys.onMenuPressed: menu()
                    TapHandler { acceptedButtons: Qt.RightButton; onTapped: t.menu() }
                    contentItem: Item {
                        IconImage { id: ico; anchors.centerIn: parent; implicitSize: 22; source: t.modelData.icon }
                        AppIcon { anchors.centerIn: parent; visible: ico.status === Image.Error || !t.modelData.icon; name: t.app; source: "" }
                        Rectangle {
                            visible: t.modelData.status === Status.NeedsAttention
                            x: 23; y: 3; width: 12; height: 12; radius: 6; color: Theme.tileSecondary
                            Rectangle { anchors.centerIn: parent; width: 8; height: 8; radius: 4; color: Theme.warning }
                        }
                    }
                    Component {
                        id: trayMenu
                        Menu {
                            id: menu
                            property var path: [] // open submenus
                            width: 260
                            checks: opener.children.values.some(e => e.checkState !== Qt.Unchecked)
                            entries: [
                                ...(path.length ? [{ text: path[path.length - 1].text, icon: "left", run: () => { menu.path = menu.path.slice(0, -1); return true } }] : []),
                                ...opener.children.values.filter(e => e.isSeparator || e.text).map(e => e.isSeparator ? { separator: true } : {
                                    text: e.text.replace(/_(.)/g, "$1"), enabled: e.enabled, children: e.hasChildren, checked: e.checkState !== Qt.Unchecked,
                                    run: () => { if (e.hasChildren) { menu.path = [...menu.path, e]; return true } e.triggered(); Dash.close() } })
                            ]
                            QsMenuOpener { id: opener; menu: menu.path.length ? menu.path[menu.path.length - 1] : t.modelData.menu }
                        }
                    }
                }
            }
        }
    }
}
