import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components
import qs.services

Column {
    id: m
    width: parent?.width ?? 0
    spacing: 10
    RowLayout {
        visible: Bt.service && Bt.adapter !== null
        width: parent.width
        spacing: 12
        Well { icon: "bluetooth"; lit: Bt.on }
        Column {
            Layout.fillWidth: true
            Txt { text: Bt.on ? "Bluetooth is on" : "Bluetooth is off"; size: Theme.titleSize; weight: Font.DemiBold }
            Mono { text: Bt.on ? `${Bt.connected || "None"} connected` : "Radio off" }
        }
        Btn { kind: "inset"; implicitHeight: 26; pad: 8; iconName: "power"; iconSize: 12; text: Store.bluetoothAtBoot ? "boot: on" : "boot: off"; size: 10; weight: Font.Medium; family: Theme.mono; fg: Store.bluetoothAtBoot || lit ? Theme.text : Theme.textSecondary; tip: "State at boot"; onClicked: Store.bluetoothAtBoot = !Store.bluetoothAtBoot }
        Toggle { on: Bt.on; label: "Bluetooth"; onClicked: Bt.adapter.enabled = !Bt.on }
    }
    Column {
        visible: !Bt.service || Bt.adapter === null
        width: parent.width
        topPadding: 14; bottomPadding: 14
        spacing: 12
        Txt { anchors.horizontalCenter: parent.horizontalCenter; text: Bt.service ? "No Bluetooth adapter" : "Bluetooth isn't set up"; size: Theme.titleSize; weight: Font.DemiBold }
        Txt { visible: !Bt.service; width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap; text: "Its system service is off. Turning it on asks for your password."; size: 12; color: Theme.textSecondary }
        Btn { visible: !Bt.service; anchors.horizontalCenter: parent.horizontalCenter; kind: "filled"; implicitHeight: 30; pad: 12; text: "Enable Bluetooth service"; onClicked: Bt.enableService() }
    }
    Column {
        visible: Bt.on
        width: parent.width
        spacing: 6
        ProbeHeader { width: parent.width; title: "Recent devices"; check: Bt.check; checked: Bt.checked; onAgain: Bt.probe() }
        Column {
            width: parent.width
            spacing: 2
            Txt { visible: Bt.paired.length === 0; leftPadding: 8; text: "No paired devices"; size: 12; color: Theme.textSecondary }
            Repeater { model: ScriptModel { values: Bt.paired } DevRow {} }
        }
        Btn { visible: Bt.scan !== "scanning"; implicitHeight: 26; pad: 8; iconName: "search"; iconSize: 13; text: "Scan to pair a new device"; onClicked: Bt.scanNew() }
        Row { visible: Bt.scan === "scanning"; height: 26; leftPadding: 8; spacing: 8; Spinner { anchors.verticalCenter: parent.verticalCenter } Txt { anchors.verticalCenter: parent.verticalCenter; text: "Scanning… put the device in pairing mode"; size: 12; color: Theme.textSecondary } }
        Scroller { visible: Bt.scan !== "idle" && Bt.nearby.length > 0; width: parent.width; height: Math.min(contentHeight, 188); spacing: 2; Repeater { model: ScriptModel { values: Bt.nearby } DevRow { fresh: true } } }
        Txt { visible: !!Bt.error; width: parent.width; leftPadding: 8; wrapMode: Text.Wrap; elide: Text.ElideNone; text: Bt.error; size: 12; color: Theme.warning }
    }
    component DevRow: Btn {
        id: d
        required property var modelData
        property bool fresh
        readonly property bool busy: modelData.pairing || modelData.state === 2 || modelData.state === 3 // disconnecting, connecting
        kind: "row"
        width: parent?.width ?? 0
        implicitHeight: 36
        Accessible.name: `${modelData.name}, ${status.text}`
        onClicked: fresh ? Bt.pair(modelData) : modelData.connected ? modelData.disconnect() : modelData.connect()
        TapHandler { acceptedButtons: Qt.RightButton; enabled: !d.fresh; onTapped: Pop.toggle(d, forget, { alignRight: true, gap: 2 }) }
        Component { id: forget; Menu { width: 180; entries: [{ text: "Forget this device", run: () => { d.modelData.forget() } }] } }
        contentItem: RowLayout {
            spacing: 10
            Item { Layout.preferredWidth: -2 }
            Icon { name: Bt.icon(d.modelData); size: 17; stroke: 1.8 }
            Txt { Layout.fillWidth: true; text: d.modelData.name; weight: d.modelData.connected ? Font.DemiBold : Font.Normal }
            Spinner { visible: d.busy }
            Mono { id: status; text: d.modelData.pairing ? "Pairing…" : d.busy ? "Connecting…" : d.modelData.connected ? "Connected" + (d.modelData.batteryAvailable ? ` · ${Math.round(d.modelData.battery * 100)}%` : "") : d.fresh ? "Pair" : Bt.check > 0 ? "Checking…" : "Not connected" }
            Item { Layout.preferredWidth: -2 }
        }
    }
}
