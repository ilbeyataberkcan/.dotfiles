// Warning or info mark that explains why an app can't be heard, with its one-click fix.
import QtQuick
import qs
import qs.services

Btn {
    id: i
    property var issue // { warn, text, fix?, run? } or null
    property real popWidth: 250
    visible: !!issue
    implicitWidth: 20
    implicitHeight: 20
    pad: 0
    iconName: issue?.warn ? "warning" : "info"
    fg: issue?.warn ? Theme.warning : Theme.textSecondary
    Accessible.name: issue?.text ?? ""
    onHoveredChanged: hovered ? Pop.show(i, tipBody, { hover: true }) : Pop.leave(i)
    onVisualFocusChanged: visualFocus ? Pop.show(i, tipBody, { hover: true }) : Pop.leave(i)
    onClicked: Pop.show(i, tipBody, {})
    Component {
        id: tipBody
        Column {
            width: i.popWidth
            padding: 12
            topPadding: 10
            bottomPadding: 10
            spacing: 8
            Txt { width: parent.width - 24; wrapMode: Text.Wrap; elide: Text.ElideNone; size: 12; lineHeight: 16; lineHeightMode: Text.FixedHeight; text: i.issue?.text ?? "" }
            Btn { visible: !!i.issue?.fix; kind: "filled"; size: 11; text: i.issue?.fix ?? ""; onClicked: { i.issue.run(); Pop.close() } }
        }
    }
}
