import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components
import qs.services

Column {
    id: m
    width: parent?.width ?? 0
    property bool searching: false
    property string query
    spacing: 12
    RowLayout {
        width: parent.width
        spacing: 12
        Well { icon: "shield"; lit: Vpn.on }
        Column {
            Layout.fillWidth: true
            Txt { text: "PIA · " + (Vpn.on ? "On" : Vpn.busy ? "Connecting…" : "Off"); size: Theme.titleSize; weight: Font.DemiBold }
            Mono { width: parent.width; text: Vpn.on ? `Exit: ${Vpn.active.name}${Vpn.active.ms ? ` · ${Vpn.active.ms} ms` : ""}` : "Traffic goes out directly" }
        }
        Spinner { visible: Vpn.busy }
        Btn { kind: Vpn.on || Vpn.busy ? "quiet" : "primary"; implicitHeight: 30; pad: 12; text: Vpn.on ? "Disconnect" : Vpn.busy ? "Cancel" : "Connect"; onClicked: Vpn.on || Vpn.busy ? Vpn.disconnect() : Vpn.connect() }
    }
    RowLayout {
        width: parent.width
        SectionLabel { Layout.fillWidth: true; text: "Region" }
        Btn { implicitHeight: 22; pad: 6; size: 11; text: m.searching ? "Done" : "Find another"; onClicked: { m.searching = !m.searching; m.query = "" } }
    }
    Loader {
        active: m.searching; visible: active; width: parent.width
        sourceComponent: Field { placeholderText: `Search ${Vpn.regions.length} regions`; onTextChanged: m.query = text; Component.onCompleted: forceActiveFocus() }
    }
    Column {
        width: parent.width
        spacing: 2
        Repeater {
            model: Vpn.shortlist(m.query)
            Btn {
                id: r
                required property var modelData
                kind: "row"
                width: parent.width
                implicitHeight: 34
                Accessible.role: Accessible.RadioButton
                Accessible.name: modelData.name
                onClicked: Vpn.pick(modelData.id)
                contentItem: RowLayout {
                    spacing: 10
                    Item { Layout.preferredWidth: -2 }
                    Rectangle { implicitWidth: 10; implicitHeight: 10; radius: 5; color: r.modelData.id === Vpn.region ? Theme.accent : Theme.inset }
                    Txt { Layout.fillWidth: true; text: r.modelData.name }
                    Mono { text: r.modelData.id === "auto" ? "fastest" : r.modelData.ms ? r.modelData.ms + " ms" : "–" }
                    Item { Layout.preferredWidth: -2 }
                }
            }
        }
    }
}
