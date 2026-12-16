import QtQuick
import qs
import QtQuick.Templates as T

T.TextField {
    id: f
    implicitHeight: 32
    HoverHandler { cursorShape: Qt.IBeamCursor }
    leftPadding: 10
    rightPadding: 10
    verticalAlignment: TextInput.AlignVCenter
    color: Theme.text
    selectionColor: Theme.accent
    selectedTextColor: Theme.accentText
    placeholderTextColor: Theme.placeholder
    font { family: Theme.sans; pixelSize: 13 }
    background: Rectangle { radius: Theme.radius; color: Theme.inset }
    Txt { x: f.leftPadding; anchors.verticalCenter: parent.verticalCenter; visible: !f.text; text: f.placeholderText; color: Theme.placeholder }
}
