import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components
import qs.services

import Quickshell.Hyprland

Item {
    id: m
    implicitWidth: row.implicitWidth + 24
    readonly property int active: Hyprland.focusedMonitor?.activeWorkspace?.id ?? 0
    function focusActive() { (rep.itemAt(active - 1) ?? rep.itemAt(0)).forceActiveFocus(Qt.OtherFocusReason) }
    Row {
        id: row
        anchors.centerIn: parent
        spacing: 4
        Repeater {
            id: rep
            model: 10
            Btn {
                id: b
                required property int index
                readonly property int ws: index + 1
                readonly property bool on: m.active === ws
                readonly property bool used: (Hyprland.workspaces.values.find(w => w.id === ws)?.toplevels.values.length ?? 0) > 0
                kind: on ? "primary" : used ? "filled" : "quiet"
                implicitWidth: 36
                implicitHeight: 44
                Accessible.name: `Workspace ${ws}, ${on ? "active" : used ? "has windows" : "empty"}`
                onClicked: Hyprland.dispatch(`hl.dsp.focus({ workspace = ${ws} })`)
                Keys.onLeftPressed: rep.itemAt((index + 9) % 10).forceActiveFocus(Qt.TabFocusReason)
                Keys.onRightPressed: rep.itemAt((index + 1) % 10).forceActiveFocus(Qt.TabFocusReason)
                contentItem: Item {
                    Mono { anchors { horizontalCenter: parent.horizontalCenter; verticalCenter: parent.verticalCenter; verticalCenterOffset: -4 } text: b.ws % 10; size: 14; weight: Font.Medium; color: b.fg }
                    Rectangle { visible: b.on || b.used; anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 6 } width: 4; height: 4; radius: 2; color: b.on ? Theme.accentText : Theme.textSecondary }
                }
            }
        }
    }
}
