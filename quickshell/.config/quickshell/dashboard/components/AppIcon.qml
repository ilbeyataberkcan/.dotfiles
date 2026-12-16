// The app's real icon, or its initials on a tinted tile.
import QtQuick
import qs
import Quickshell.Widgets
import qs.services

ClippingRectangle {
    id: a
    property string name
    property string source: Apps.icon(name)
    property real size: 24
    implicitWidth: size
    implicitHeight: size
    radius: size < 20 ? 5 : Theme.radius
    color: img.status === Image.Ready ? "transparent" : Theme.appTile(Apps.hue(name))
    Image {
        id: img
        anchors.fill: parent
        source: a.source
        sourceSize { width: 64; height: 64 }
        asynchronous: true
        mipmap: true
    }
    Mono { anchors.centerIn: parent; visible: img.status !== Image.Ready; text: Apps.initials(a.name); color: Theme.text; weight: Font.DemiBold; size: a.size < 20 ? 8 : a.size < 28 ? 9 : 10 }
}
