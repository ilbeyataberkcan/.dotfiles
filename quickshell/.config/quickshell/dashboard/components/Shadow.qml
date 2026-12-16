import QtQuick
import qs
import QtQuick.Effects

RectangularShadow {
    property var spec: Theme.shadowTile
    z: -1
    radius: Theme.radiusLarge
    blur: spec.blur
    offset.y: spec.y
    color: spec.color
}
