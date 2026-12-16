import QtQuick

// Section label on the left, tabs in the exact centre.
Item {
    id: h
    property alias title: label.text
    property alias model: tabs.model
    property alias current: tabs.current
    signal picked(string key)
    implicitHeight: 24
    SectionLabel { id: label; anchors.verticalCenter: parent.verticalCenter }
    Tabs { id: tabs; anchors.centerIn: parent; onPicked: k => h.picked(k) }
}
