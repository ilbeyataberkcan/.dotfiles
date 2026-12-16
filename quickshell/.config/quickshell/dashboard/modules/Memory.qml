import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components
import qs.services

ColumnLayout {
    id: m
    readonly property real used: Sys.memUsed / Sys.memTotal
    spacing: 10
    RowLayout {
        SectionLabel { Layout.fillWidth: true; text: "Memory" }
        Mono { text: Math.round(m.used * 100) + "% used" }
    }
    Metric { value: (Sys.memUsed / 1048576).toFixed(1); unit: ` / ${(Sys.memTotal / 1048576).toFixed(1)} GB` }
    Spark { Layout.fillWidth: true; Layout.fillHeight: true; values: Sys.memHistory; label: "Memory, last 60 seconds" }
    RowLayout {
        id: bars
        spacing: 14
        Gauge { Layout.fillWidth: true; label: "RAM"; value: Math.round(m.used * 100) + "%"; fraction: m.used }
        Gauge { visible: Sys.swapTotal > 0; Layout.fillWidth: false; Layout.preferredWidth: (m.width - 14) / 3; label: "Swap"; value: (Sys.swapUsed / 1048576).toFixed(1); total: Math.round(Sys.swapTotal / 1048576) + " GB"; fraction: Sys.swapUsed / (Sys.swapTotal || 1) }
    }
}
