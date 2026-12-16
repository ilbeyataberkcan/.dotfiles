// Popover list. entries: [{ text, icon?, hint?, checked?, chip?, enabled?, separator?, children?, run? }]
// `run` returning true keeps the popover open.
import QtQuick
import qs
import QtQuick.Layouts
import qs.services

Column {
    id: menu
    property var entries: []
    property real rowHeight: 32
    property real textSize: 12
    property bool checks: entries.some(e => e.checked)
    padding: 6
    spacing: 2
    width: 300
    Accessible.role: Accessible.PopupMenu

    function move(from, d) {
        for (let i = from + d; i >= 0 && i < rep.count; i += d)
            if (rep.itemAt(i).enabled && !menu.entries[i].separator) return rep.itemAt(i).forceActiveFocus(Qt.TabFocusReason)
    }
    Repeater {
        id: rep
        model: menu.entries
        Btn {
            id: row
            required property var modelData
            required property int index
            kind: "row"
            width: menu.width - 12
            implicitHeight: modelData.separator ? 6 : menu.rowHeight
            visible: !modelData.hidden
            enabled: !modelData.separator && modelData.enabled !== false
            text: modelData.text ?? ""
            Keys.onUpPressed: menu.move(index, -1)
            Keys.onDownPressed: menu.move(index, 1)
            onClicked: { const run = modelData.run; if (run && !run()) Pop.close() }
            contentItem: RowLayout {
                visible: !row.modelData.separator
                spacing: 8
                Item { Layout.preferredWidth: 0 }
                Icon { visible: menu.checks; name: "check"; stroke: 2.4; color: Theme.text; opacity: row.modelData.checked ? 1 : 0 }
                Icon { visible: !!row.modelData.icon; name: row.modelData.icon ?? ""; size: 16; stroke: 1.8; color: Theme.textSecondary }
                Txt { Layout.fillWidth: true; text: row.text; size: menu.textSize }
                Mono { visible: !!row.modelData.chip; text: row.modelData.chip ?? ""; size: Theme.chip; font.letterSpacing: 0.54 }
                Mono { visible: !!row.modelData.hint; text: row.modelData.hint ?? ""; size: Theme.micro }
                Icon { visible: !!row.modelData.children; name: "right"; size: 11 }
                Item { Layout.preferredWidth: 0 }
            }
        }
    }
}
