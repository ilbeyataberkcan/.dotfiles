import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components
import qs.services

Item {
    implicitWidth: row.implicitWidth + 22
    Row {
        id: row
        x: 14
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8
        Icon { anchors.verticalCenter: parent.verticalCenter; name: "shield"; size: 15 }
        Txt { anchors.verticalCenter: parent.verticalCenter; text: !Vault.running ? "Not running" : !Vault.known ? "Signed out" : Vault.locked ? "Locked" : "Unlocked"; size: 12; color: Theme.textSecondary }
        Btn {
            kind: enabled ? "filled" : "quiet"
            implicitWidth: 34; implicitHeight: 34; pad: 0
            iconName: "lock"; iconSize: 15
            enabled: Vault.known && !Vault.locked
            tip: "Lock Bitwarden now"
            onClicked: Vault.lock()
        }
    }
}
