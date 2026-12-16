import QtQuick
import QtQuick.Layouts
import qs

// "VRAM   5.1 / 8.0 GB" over a bar.
ColumnLayout {
    id: g
    property string label
    property string value
    property string total
    property real fraction
    spacing: 5
    RowLayout {
        spacing: 0
        Mono { Layout.fillWidth: true; text: g.label; size: Theme.micro }
        Mono { text: g.value; color: Theme.text }
        Mono { visible: !!g.total; text: " / " + g.total }
    }
    Bar { Layout.fillWidth: true; fraction: g.fraction }
}
