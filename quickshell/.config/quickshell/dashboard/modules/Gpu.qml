import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components
import qs.services

ColumnLayout {
    readonly property bool available: Sys.gpuState !== "none"
    readonly property bool on: Sys.gpuState === "on"
    readonly property bool hot: Sys.gpuTemp > 80
    spacing: 10
    RowLayout {
        spacing: 0
        Txt { Layout.fillWidth: true; text: Sys.gpuName || "GPU"; weight: Font.DemiBold }
        Mono { visible: on; text: `${Sys.gpuGhz.toFixed(2)} GHz · ` }
        Mono { id: temp; visible: on; text: `${Math.round(Sys.gpuTemp)} °C`; color: hot ? Theme.warning : Theme.textSecondary
            HoverHandler { enabled: hot; onHoveredChanged: hovered ? Pop.hint(temp, "Above 80 °C") : Pop.leave(temp) } }
        Mono { visible: !on; text: "Asleep" }
    }
    Metric { value: on ? Math.round(Sys.gpu * 100) : "–"; unit: on ? "%" : "" }
    Spark { Layout.fillWidth: true; Layout.fillHeight: true; values: Sys.gpuHistory; label: "GPU, last 60 seconds" }
    Gauge { Layout.fillWidth: true; label: "VRAM"; value: (Sys.vramUsed / 1024).toFixed(1); total: (Sys.vramTotal / 1024).toFixed(1) + " GB"; fraction: Sys.vramUsed / (Sys.vramTotal || 1) }
}
