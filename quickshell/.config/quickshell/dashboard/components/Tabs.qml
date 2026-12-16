// Quiet text tabs. model: [{ key, label, icon? }]
import QtQuick
import qs
import QtQuick.Templates as T

Row {
    id: tabs
    property var model
    property string current
    signal picked(string key)
    spacing: 0
    Accessible.role: Accessible.PageTabList

    Repeater {
        id: rep
        model: tabs.model
        T.AbstractButton {
            id: tab
            required property var modelData
            required property int index
            readonly property bool on: tabs.current === modelData.key
            text: modelData.label
            hoverEnabled: true
            HoverHandler { enabled: !tab.on; cursorShape: Qt.PointingHandCursor }
            focusPolicy: Qt.StrongFocus
            implicitWidth: label.implicitWidth + 16
            implicitHeight: 24
            opacity: on ? Theme.tabActive : hovered || visualFocus ? Theme.tabHover : Theme.tabIdle
            Behavior on opacity { NumberAnimation { duration: Theme.fast } }
            Accessible.role: Accessible.PageTab
            Accessible.name: text
            onClicked: tabs.picked(modelData.key)
            function step(d) { const t = rep.itemAt((index + d + rep.count) % rep.count); t.forceActiveFocus(Qt.TabFocusReason); t.click() }
            Keys.onLeftPressed: step(-1)
            Keys.onRightPressed: step(1)
            background: Rectangle { radius: Theme.radius; color: tab.visualFocus ? Theme.focusFill : Theme.clear }
            contentItem: Item {
                Row {
                    id: label
                    anchors.centerIn: parent
                    spacing: 6
                    Icon { visible: !!tab.modelData.icon; name: tab.modelData.icon ?? ""; size: 13; color: Theme.text; anchors.verticalCenter: parent.verticalCenter }
                    Txt { text: tab.text; size: 12; weight: Font.Medium }
                }
            }
        }
    }
}
