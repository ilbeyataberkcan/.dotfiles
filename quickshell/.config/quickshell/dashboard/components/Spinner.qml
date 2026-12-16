import QtQuick
import qs
import QtQuick.Shapes

Shape {
    id: s
    implicitWidth: 12
    implicitHeight: 12
    preferredRendererType: Shape.CurveRenderer
    ShapePath { strokeColor: Theme.off; strokeWidth: 2; fillColor: "transparent"; PathAngleArc { centerX: 6; centerY: 6; radiusX: 5; radiusY: 5; startAngle: 0; sweepAngle: 360 } }
    ShapePath { strokeColor: Theme.text; strokeWidth: 2; fillColor: "transparent"; PathAngleArc { centerX: 6; centerY: 6; radiusX: 5; radiusY: 5; startAngle: -135; sweepAngle: 90 } }
    RotationAnimator on rotation { from: 0; to: 360; duration: Theme.spinner; loops: Animation.Infinite; running: s.visible }
}
