import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components
import qs.services

Item {
    id: m
    implicitWidth: Math.max(time.implicitWidth, date.implicitWidth) + 28
    property date month
    readonly property date now: clock.date
    SystemClock { id: clock; precision: SystemClock.Minutes }

    function isoWeek(d) { // the ISO week belongs to the year of its Thursday
        const t = new Date(d.getFullYear(), d.getMonth(), d.getDate() + 4 - (d.getDay() || 7))
        return Math.ceil(((t - new Date(t.getFullYear(), 0, 1)) / 86400000 + 1) / 7)
    }
    function open(hover) { if (!Pop.pinned) month = new Date(now.getFullYear(), now.getMonth(), 1); Pop.show(m, calendar, { hover }) }

    Btn {
        anchors { fill: parent; margins: 8 }
        pad: 6
        Accessible.name: "Calendar"
        onHoveredChanged: hovered ? m.open(true) : Pop.leave(m)
        onClicked: Pop.pinned && Pop.anchor === m ? Pop.close() : Pop.dismissed === m ? Pop.dismissed = null : m.open(false)
        contentItem: Item {
            Column {
                anchors.centerIn: parent
                spacing: 3
                Txt { id: time; text: Qt.formatTime(m.now, "HH:mm"); size: Theme.clockSize; lineHeight: size; lineHeightMode: Text.FixedHeight; font { family: Theme.display; letterSpacing: -0.5; features: ({ tnum: 1 }) } }
                Txt { id: date; text: `${Qt.formatDate(m.now, "ddd d MMM")} · W${m.isoWeek(m.now)}`; size: 11; color: Theme.textSecondary }
            }
        }
    }
    Component {
        id: calendar
        Column {
            width: 300
            padding: 14
            spacing: 8
            RowLayout {
                width: 272
                spacing: 2
                Txt { Layout.fillWidth: true; text: Qt.formatDate(m.month, "MMMM yyyy"); size: Theme.titleSize; weight: Font.DemiBold }
                Repeater {
                    model: [-1, 1]
                    Btn { required property int modelData; implicitWidth: 28; implicitHeight: 28; pad: 0; iconName: modelData < 0 ? "left" : "right"; Accessible.name: modelData < 0 ? "Previous month" : "Next month"
                        onClicked: m.month = new Date(m.month.getFullYear(), m.month.getMonth() + modelData, 1) }
                }
            }
            Grid {
                columns: 7
                columnSpacing: 2; rowSpacing: 2
                Repeater {
                    model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
                    Mono { required property string modelData; width: 260 / 7; text: modelData; size: Theme.micro; horizontalAlignment: Text.AlignHCenter }
                }
                Repeater {
                    model: 42
                    Rectangle {
                        required property int index
                        readonly property date day: new Date(m.month.getFullYear(), m.month.getMonth(), index - (m.month.getDay() + 6) % 7 + 1)
                        readonly property bool inside: day.getMonth() === m.month.getMonth()
                        readonly property bool today: day.toDateString() === m.now.toDateString()
                        visible: inside || index < 7
                        width: 260 / 7; height: 30; radius: Theme.radius
                        color: today && inside ? Theme.accent : "transparent"
                        Mono { anchors.centerIn: parent; visible: parent.inside; text: parent.day.getDate(); size: 12; weight: parent.today ? Font.DemiBold : Font.Normal
                            color: parent.today ? Theme.accentText : parent.index % 7 > 4 ? Theme.textSecondary : Theme.text }
                    }
                }
            }
        }
    }
}
