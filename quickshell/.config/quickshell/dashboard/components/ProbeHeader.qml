import QtQuick
import QtQuick.Layouts

RowLayout { // "RECENT NETWORKS   Checking 1/3  (again)"
    id: h
    property alias title: label.text
    property int check
    property bool checked
    signal again
    spacing: 8
    SectionLabel { id: label; Layout.fillWidth: true }
    Spinner { visible: h.check > 0 }
    Mono { text: h.check > 0 ? `Checking ${h.check}/3` : h.checked ? "Checked 3×" : ""; size: 10 }
    Btn { implicitWidth: 24; pad: 0; iconName: "refresh"; iconSize: 13; enabled: h.check === 0; tip: "Check again"; onClicked: h.again() }
}
