import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components
import qs.services

Item {
    id: m
    implicitWidth: row.implicitWidth + (warn.visible ? 26 : 32)
    readonly property date booted: new Date(Date.now() - Sys.uptime * 1000)
    readonly property string up: {
        const min = Math.floor(Sys.uptime / 60), d = Math.floor(min / 1440), h = Math.floor(min / 60) % 24
        return d ? `Up ${d} d ${h} h` : h ? `Up ${h} h ${min % 60} min` : `Up ${min} min`
    }
    Row {
        id: row
        x: 16
        anchors.verticalCenter: parent.verticalCenter
        spacing: 12
        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            Txt { text: m.up; size: 14; weight: Font.Medium }
            Mono { text: "Booted " + Qt.formatDateTime(m.booted, "ddd d MMM, HH:mm"); size: Theme.micro }
        }
        Btn {
            id: warn
            visible: Health.failed.length > 0
            implicitHeight: 36
            kind: "inset"; fill: Theme.warningTint; fg: Theme.warning
            iconName: "warning"; iconSize: 13
            text: Health.failed.length === 1 ? "1 failed unit" : Health.failed.length + " failed units"
            size: 11; weight: Font.Medium; family: Theme.mono
            onClicked: Pop.toggle(m, units, {})
        }
    }
    Component {
        id: units
        Column {
            width: 300
            padding: 12
            spacing: 14
            Repeater {
                model: Health.failed
                Column {
                    id: u
                    required property var modelData
                    width: 276
                    spacing: 6
                    Mono { width: parent.width; text: u.modelData.unit; size: 12; color: Theme.warning }
                    Txt { width: parent.width; text: `Failed${u.modelData.when ? " " + Fmt.ago(u.modelData.when) : ""} · ${u.modelData.why}`; size: 12; color: Theme.textSecondary }
                    Mono { width: parent.width; wrapMode: Text.WrapAnywhere; elide: Text.ElideNone; text: `journalctl ${u.modelData.user ? "--user " : ""}-u ${u.modelData.unit.replace(/\.service$/, "")}` }
                }
            }
        }
    }
}
