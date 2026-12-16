// The one popover on screen. Dashboard.qml draws it on the root layer, so no list can clip it.
// opts: hover (closes when the pointer leaves), above, alignRight, gap, width
pragma Singleton
import QtQuick
import Quickshell
import qs

Singleton {
    id: pop
    property Item anchor: null
    property Component body: null
    property var opts: ({})
    property string hintText
    property bool hovered: false // set by the layer while the pointer is over the popover
    readonly property bool pinned: body !== null && !opts.hover

    // A click elsewhere closes the popover and still reaches what it hit. `dismissed` stops that same click from
    // reopening the popover on its own button, or from closing the dashboard.
    property Item dismissed: null
    function dismiss() { dismissed = anchor; forget.restart(); close() }
    Timer { id: forget; interval: 400; onTriggered: pop.dismissed = null }

    function show(item, component, options) {
        if (options.hover && pinned) return // a hover never replaces something opened on purpose
        grace.stop()
        opts = options
        anchor = item
        body = component
    }
    function toggle(item, component, options) {
        if (pinned && anchor === item) close()
        else if (dismissed === item) dismissed = null
        else show(item, component, options)
    }
    function hint(item, text) { if (pinned) return; hintText = text; show(item, hintBody, { hover: true }) }
    function leave(item) { if (opts.hover && anchor === item) grace.restart() }
    function close() { grace.stop(); body = null; anchor = null; opts = {}; hovered = false }

    onHoveredChanged: if (opts.hover) hovered ? grace.stop() : grace.restart()
    Timer { id: grace; interval: 140; onTriggered: if (!pop.hovered && !pop.pinned) pop.close() }

    property Component hintBody: Component {
        Text {
            padding: 8; leftPadding: 10; rightPadding: 10
            width: Math.min(implicitWidth, 320)
            wrapMode: Text.Wrap
            text: pop.hintText
            textFormat: Text.PlainText
            color: Theme.text
            font { family: Theme.sans; pixelSize: 12 }
        }
    }
}
