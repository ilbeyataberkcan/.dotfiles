import QtQuick
import qs
import QtQuick.Shapes

Shape {
    id: icon
    property string name
    property color color: Theme.textSecondary
    property real size: 14
    property real stroke: 2
    readonly property bool filled: Icons.filled.includes(name)

    implicitWidth: size
    implicitHeight: size
    preferredRendererType: Shape.CurveRenderer
    Accessible.ignored: true

    ShapePath {
        scale: Qt.size(icon.size / 24, icon.size / 24)
        strokeColor: icon.filled ? "transparent" : icon.color
        strokeWidth: icon.filled ? 0 : icon.stroke * icon.size / 24
        fillColor: icon.filled ? icon.color : "transparent"
        capStyle: ShapePath.RoundCap
        joinStyle: ShapePath.RoundJoin
        PathSvg { path: Icons.paths[icon.name] ?? "" }
    }
}
