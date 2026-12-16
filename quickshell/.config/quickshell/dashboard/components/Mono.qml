import QtQuick
import qs

Text {
    property real size: 11
    property int weight: Font.Normal
    color: Theme.textSecondary
    textFormat: Text.PlainText
    font { family: Theme.mono; pixelSize: size; weight: weight }
    elide: Text.ElideRight
}
