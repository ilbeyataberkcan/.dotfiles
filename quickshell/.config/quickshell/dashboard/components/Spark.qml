// 60 s of history, newest on the right. values and second share one scale of 0..max.
import QtQuick
import qs
import QtQuick.Shapes

Item {
    id: s
    property var values: []
    property var second: null // thin dashed line
    property real max: 1
    property int points: 30
    property string label
    Accessible.role: Accessible.Graphic
    Accessible.name: label

    function line(v) {
        const n = v.length
        return v.map((y, i) => Qt.point(width * (points - n + i) / (points - 1), height - 1 - Math.max(0, Math.min(1, y / (max || 1))) * (height - 2)))
    }
    readonly property var main: line(values)
    readonly property var area: main.length > 1 ? [Qt.point(main[0].x, height), ...main, Qt.point(width, height), Qt.point(main[0].x, height)] : []

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath { strokeWidth: -1; fillColor: Qt.rgba(241 / 255, 241 / 255, 245 / 255, 0.07); PathPolyline { path: s.area } }
        ShapePath { strokeColor: Theme.textSecondary; strokeWidth: 1.5; fillColor: "transparent"; joinStyle: ShapePath.RoundJoin; PathPolyline { path: s.main } }
        ShapePath { strokeColor: s.second ? Theme.textMuted : "transparent"; strokeWidth: 1.2; fillColor: "transparent"; strokeStyle: ShapePath.DashLine; dashPattern: [3, 3]; PathPolyline { path: s.second ? s.line(s.second) : [] } }
    }
}
