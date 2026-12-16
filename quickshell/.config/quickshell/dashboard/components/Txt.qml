import QtQuick
import qs

Text {
    property real size: 13
    property int weight: Font.Normal
    color: Theme.text
    textFormat: Text.PlainText // names and titles come from apps and networks; never parse them as markup
    font { family: Theme.sans; pixelSize: size; weight: weight }
    elide: Text.ElideRight
}
