import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components
import qs.services

ColumnLayout {
    spacing: 10
    RowLayout {
        SectionLabel { Layout.fillWidth: true; text: "Disks" }
        Mono { text: Fmt.bytes(Sys.disks.reduce((s, d) => s + d.free, 0)) + " free" }
    }
    Repeater {
        model: Sys.disks
        ColumnLayout {
            id: d
            required property var modelData
            required property int index
            readonly property bool full: modelData.used > 0.9
            readonly property var io: Sys.diskRates[modelData.device]
            readonly property string ioText: {
                if (!io) return ""
                const mb = v => v >= 1e7 ? Math.round(v / 1e6) : (v / 1e6).toFixed(1)
                const r = io.read > 5e4, w = io.write > 5e4
                return r && w ? `R ${mb(io.read)} · W ${mb(io.write)} MB/s` : r ? `R ${mb(io.read)} MB/s` : w ? `W ${mb(io.write)} MB/s` : "idle"
            }
            spacing: 6
            Item { visible: d.index > 0; Layout.fillHeight: true; Layout.minimumHeight: 4 }
            Rectangle { visible: d.index > 0; Layout.fillWidth: true; Layout.preferredHeight: 1; Layout.bottomMargin: 4; color: Theme.divider }
            RowLayout {
                spacing: 8
                Mono { text: d.modelData.mount; size: 13; weight: Font.DemiBold; color: Theme.text }
                Mono { Layout.fillWidth: true; text: Fmt.bytes(d.modelData.size); size: Theme.micro }
                Mono { text: Math.round(d.modelData.used * 100) + "%"; size: 13; color: d.full ? Theme.warning : Theme.text }
            }
            Bar { Layout.fillWidth: true; fraction: d.modelData.used; warn: d.full }
            RowLayout {
                Mono { Layout.fillWidth: true; text: Fmt.bytes(d.modelData.free) + " free"; size: Theme.micro }
                Mono { text: d.ioText; size: Theme.micro }
            }
        }
    }
    Item { visible: Sys.disks.length < 2; Layout.fillHeight: true }
}
