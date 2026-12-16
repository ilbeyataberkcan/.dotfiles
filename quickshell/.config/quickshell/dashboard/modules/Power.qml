import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components
import qs.services

Item {
    id: m
    implicitWidth: btn.implicitWidth + 20
    // Same locker as Super+Shift+L, without its 3 s grace: moving the mouse off the menu would unlock it again.
    readonly property var actions: [
        { text: "Lock", icon: "lock", hint: "Super+Shift+L", ask: "Lock the screen now?", command: ["hyprlock", "-q", "--immediate-render"] },
        { text: "Log out", icon: "logout", ask: "Log out? Open apps will close.", command: ["hyprctl", "dispatch", "hl.dsp.exit()"] },
        { text: "Suspend", icon: "moon", ask: "Suspend now?", command: ["systemctl", "suspend"] },
        { text: "Reboot", icon: "refresh", ask: "Reboot now? Unsaved work will be lost.", command: ["systemctl", "reboot"] },
        { text: "Shut down", icon: "power", ask: "Shut down now? Unsaved work will be lost.", command: ["systemctl", "poweroff"] }
    ]
    property var asking: null
    Btn {
        id: btn
        anchors.centerIn: parent
        kind: "filled"
        implicitHeight: 44
        gap: 8
        iconName: "power"; iconSize: 18
        trailingIcon: "down"
        Accessible.name: "Power"
        onClicked: { m.asking = null; Pop.toggle(m, menu, { alignRight: true }) }
    }
    Component {
        id: menu
        Loader {
            width: 240
            sourceComponent: m.asking ? confirm : list
            onLoaded: if (m.asking) item.start()
        }
    }
    Component { id: list; Menu { width: 240; rowHeight: 34; textSize: 13; entries: m.actions.map(a => Object.assign({ run: () => { m.asking = a; return true } }, a)) } }
    Component {
        id: confirm
        Column {
            function start() { cancel.forceActiveFocus(Qt.OtherFocusReason) } // Enter twice must never shut down
            width: 240
            padding: 16
            spacing: 10
            Txt { width: 208; text: m.asking?.ask ?? ""; wrapMode: Text.Wrap; elide: Text.ElideNone; lineHeight: 18; lineHeightMode: Text.FixedHeight }
            Row {
                spacing: 6
                Btn { kind: "warning"; implicitHeight: 30; pad: 12; text: m.asking?.text ?? ""; weight: Font.DemiBold; onClicked: Dash.closeThen(m.asking.command) }
                Btn { id: cancel; implicitHeight: 30; text: "Cancel"; onClicked: m.asking = null }
            }
        }
    }
}
