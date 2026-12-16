// Every clickable thing. kind: quiet | filled | primary | warning | inset | row
import QtQuick
import qs
import QtQuick.Templates as T
import qs.services

T.AbstractButton {
    id: b
    property string kind: "quiet"
    property string iconName
    property real iconSize: 14
    property string trailingIcon
    property real size: 12            // text size
    property int weight: Font.Normal
    property string family: Theme.sans
    property real pad: 10
    property real gap: 6
    property real radius: Theme.radius
    property color fill: ({ quiet: Theme.clear, row: Theme.clear, filled: Theme.raised, inset: Theme.inset, primary: Theme.accent, warning: Theme.warning })[kind]
    property color fg: kind === "primary" ? Theme.accentText : kind === "warning" ? Theme.inset : lit || kind === "filled" || kind === "row" ? Theme.text : Theme.textSecondary
    property string tip
    property bool pointer: true // off where a click does nothing
    readonly property bool lit: enabled && (hovered || visualFocus)

    hoverEnabled: true
    HoverHandler { enabled: b.pointer; cursorShape: Qt.PointingHandCursor } // a disabled button keeps the arrow
    focusPolicy: Qt.StrongFocus
    opacity: enabled ? 1 : Theme.disabledOpacity
    implicitWidth: contentItem.implicitWidth + 2 * pad
    implicitHeight: 24
    Accessible.name: text || tip
    Keys.onReturnPressed: click()
    Keys.onEnterPressed: click()

    onHoveredChanged: if (tip) hovered ? Pop.hint(b, tip) : Pop.leave(b)
    onVisualFocusChanged: if (tip) visualFocus ? Pop.hint(b, tip) : Pop.leave(b)

    background: Rectangle {
        radius: b.radius
        color: !b.enabled ? b.fill
            : b.kind === "primary" ? (b.down ? Theme.accentPressed : b.lit ? Theme.accentHover : b.fill)
            : b.kind === "warning" ? (b.lit ? Theme.warningHover : b.fill)
            : b.down ? Theme.inset
            : b.visualFocus ? Theme.focusFill
            : b.hovered ? (b.kind === "filled" ? Theme.dialog : Theme.raised) : b.fill
        Behavior on color { ColorAnimation { duration: Theme.fast } }
    }
    contentItem: Item {
        readonly property real extras: (b.iconName ? b.iconSize : 0) + (b.trailingIcon ? 11 : 0) + b.gap * Math.max(0, !!b.iconName + !!b.text + !!b.trailingIcon - 1)
        implicitWidth: extras + (b.text ? label.implicitWidth : 0)
        implicitHeight: label.implicitHeight
        Row {
            id: row
            anchors.centerIn: parent
            spacing: b.gap
            Icon { visible: !!b.iconName; name: b.iconName; size: b.iconSize; color: b.fg; anchors.verticalCenter: parent.verticalCenter }
            Txt {
                id: label
                visible: !!b.text
                width: Math.min(Math.ceil(implicitWidth), b.width - 2 * b.pad - b.contentItem.extras)
                text: b.text; size: b.size; weight: b.weight; color: b.fg; font.family: b.family
                anchors.verticalCenter: parent.verticalCenter
            }
            Icon { visible: !!b.trailingIcon; name: b.trailingIcon; size: 11; stroke: 2.4; color: b.fg; anchors.verticalCenter: parent.verticalCenter }
        }
    }
}
