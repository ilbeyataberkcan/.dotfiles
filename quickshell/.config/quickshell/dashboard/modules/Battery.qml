import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components
import qs.services

import Quickshell.Services.UPower

Item { // laptops only
    id: m
    readonly property var d: UPower.displayDevice
    readonly property bool available: d?.ready && d.isLaptopBattery
    readonly property real remaining: UPower.onBattery ? d.timeToEmpty : d.timeToFull
    readonly property bool low: UPower.onBattery && d.percentage < 0.15
    implicitWidth: available ? row.implicitWidth + 32 : 0
    Row {
        id: row
        anchors.centerIn: parent
        spacing: 10
        Icon { anchors.verticalCenter: parent.verticalCenter; name: "battery"; size: 18; color: m.low ? Theme.warning : Theme.textSecondary }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            Txt { text: Math.round((m.d?.percentage ?? 0) * 100) + "%"; size: 14; weight: Font.Medium; color: m.low ? Theme.warning : Theme.text }
            Mono { size: Theme.micro; text: UPower.onBattery ? (m.remaining ? `${Math.floor(m.remaining / 3600)} h ${Math.floor(m.remaining / 60) % 60} min left` : "On battery") : m.remaining ? `Full in ${Math.floor(m.remaining / 3600)} h ${Math.floor(m.remaining / 60) % 60} min` : "Plugged in" }
        }
    }
}
