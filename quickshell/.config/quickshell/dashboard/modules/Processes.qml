import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components
import qs.services

Item {
    id: m
    property bool ram: false
    property var shown: null   // process in the details popover
    property bool confirming: false
    function value(p) { return ram ? Fmt.bytes(p.mem) : (p.cpu * 100).toFixed(1) + "%" }
    RowLayout {
        anchors { fill: parent; leftMargin: 16; rightMargin: 8 }
        spacing: 12
        SectionLabel { text: "Processes" }
        Tabs { model: [{ key: "cpu", label: "CPU" }, { key: "ram", label: "RAM" }]; current: m.ram ? "ram" : "cpu"; onPicked: k => m.ram = k === "ram" }
        Row {
            id: grid
            Layout.fillWidth: true
            spacing: 4
            Repeater {
                model: 4
                Btn {
                    id: b
                    required property int index
                    readonly property var p: (m.ram ? Procs.mem : Procs.cpu)[index] ?? null
                    readonly property string app: p ? Apps.label(p.name) : ""
                    kind: "row"
                    visible: p !== null
                    width: (grid.width - 12) / 4
                    implicitHeight: 42
                    Accessible.name: p ? `${app}, ${m.value(p)}` : ""
                    onClicked: { m.shown = p; m.confirming = false; Pop.toggle(b, details, { above: true, gap: 15 }) }
                    contentItem: RowLayout { // name over value: side by side, names shrank to one letter
                        spacing: 8
                        Item { Layout.preferredWidth: 0 }
                        AppIcon { name: b.app; source: b.p ? Apps.icon(b.p.name) : "" }
                        ColumnLayout {
                            spacing: 0
                            Txt { Layout.fillWidth: true; text: b.app; size: 12 }
                            Mono { text: b.p ? m.value(b.p) : ""; size: Theme.micro }
                        }
                    }
                }
            }
        }
    }
    Component {
        id: details
        Column {
            id: box
            readonly property var p: [...Procs.cpu, ...Procs.mem].find(x => x.pid === m.shown.pid) ?? m.shown
            readonly property bool mine: p.mine
            width: 280
            padding: 14
            spacing: 10
            Txt { width: 252; text: Apps.label(box.p.name); size: 14; weight: Font.DemiBold }
            Grid {
                columns: 2
                columnSpacing: 16; rowSpacing: 6
                Repeater {
                    model: ["PID", box.p.pid + (box.p.count > 1 ? ` + ${box.p.count - 1} more` : ""), "User", box.mine ? `${box.p.uid} (you)` : box.p.uid === 0 ? "0 (root)" : box.p.uid,
                            "CPU", (box.p.cpu * 100).toFixed(1) + "%", "RAM", Fmt.bytes(box.p.mem), "Started", Fmt.ago(box.p.since * 1000)]
                    Mono { required property var modelData; required property int index; text: modelData; color: index % 2 ? Theme.text : Theme.textSecondary }
                }
            }
            Txt { visible: m.confirming; width: 252; wrapMode: Text.Wrap; elide: Text.ElideNone; text: `End ${Apps.label(box.p.name)}? Unsaved work will be lost.`; size: 12 }
            Row {
                spacing: 6
                Btn { visible: !m.confirming; kind: "filled"; implicitHeight: 30; text: "End process"; enabled: box.mine; onClicked: m.confirming = true }
                Btn { visible: m.confirming; kind: "warning"; implicitHeight: 30; pad: 12; weight: Font.DemiBold; text: "End process"; onClicked: { Procs.end(box.p); Pop.close() } }
                Btn { visible: m.confirming; implicitHeight: 30; text: "Cancel"; onClicked: m.confirming = false }
            }
        }
    }
}
