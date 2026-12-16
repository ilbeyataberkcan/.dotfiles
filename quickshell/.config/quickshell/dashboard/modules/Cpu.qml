import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components
import qs.services

ColumnLayout {
    spacing: 10
    RowLayout {
        Txt { Layout.fillWidth: true; text: Sys.cpuModel; weight: Font.DemiBold }
        Mono { text: `${Sys.ghz.toFixed(1)} GHz` + (Sys.cpuTemp ? ` · ${Math.round(Sys.cpuTemp)} °C` : "") }
    }
    Metric { value: Math.round(Sys.cpu * 100); unit: "%" }
    Spark { Layout.fillWidth: true; Layout.fillHeight: true; values: Sys.cpuHistory; label: "CPU, last 60 seconds" }
    ColumnLayout {
        spacing: 4
        Mono { text: "Per-core load"; size: Theme.micro }
        Row {
            id: bars
            Layout.fillWidth: true
            Layout.preferredHeight: 20
            spacing: 2
            Repeater {
                model: Sys.cores.length
                Rectangle {
                    required property int index
                    readonly property real load: Sys.cores[index] ?? 0
                    width: (bars.width - 2 * (Sys.cores.length - 1)) / Sys.cores.length
                    height: 20; radius: Theme.radiusTrack
                    color: Theme.inset
                    Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: parent.load * 20; radius: Math.min(Theme.radiusTrack, height / 2); color: parent.load * 100 > Theme.hotThreshold ? Theme.warning : Theme.accentHover }
                }
            }
        }
    }
}
