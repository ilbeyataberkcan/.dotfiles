import QtQuick
import qs
import QtQuick.Templates as T

// `on` is owned by the caller; a click only asks for a change, so the knob always shows the real state.
T.AbstractButton {
    id: sw
    property bool on
    property string label
    implicitWidth: 30
    implicitHeight: 18
    hoverEnabled: true
    HoverHandler { cursorShape: Qt.PointingHandCursor }
    focusPolicy: Qt.StrongFocus
    opacity: enabled ? 1 : Theme.disabledOpacity
    Accessible.role: Accessible.CheckBox
    Accessible.name: label
    Accessible.checked: on
    Keys.onReturnPressed: click()
    background: Rectangle {
        radius: 9
        color: sw.on ? (sw.hovered || sw.visualFocus ? Theme.accentHover : Theme.accent) : sw.visualFocus ? Theme.focusFill : sw.hovered ? Theme.raised : Theme.inset
        Behavior on color { ColorAnimation { duration: Theme.fast } }
    }
    contentItem: Item {
        Rectangle {
            x: sw.on ? 15 : 3; y: 3
            width: 12; height: 12; radius: 6
            color: sw.on ? Theme.accentText : Theme.textSecondary
            Behavior on x { NumberAnimation { duration: Theme.medium; easing.type: Easing.OutCubic } }
        }
    }
}
