import QtQuick
import qs

// Big figure with its unit on the same baseline.
Item {
    property alias value: big.text
    property alias unit: small.text
    implicitWidth: small.x + small.implicitWidth
    implicitHeight: 38
    Txt { id: big; anchors.baseline: parent.top; anchors.baselineOffset: 33; size: Theme.metricSize; weight: Font.Light; font { family: Theme.display; letterSpacing: -0.76 } }
    Txt { id: small; x: big.implicitWidth + 2; anchors.baseline: big.baseline; size: 15; weight: Font.Light; color: Theme.textSecondary }
}
