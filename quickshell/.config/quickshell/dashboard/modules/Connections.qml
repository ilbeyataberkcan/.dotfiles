import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components
import qs.services

Column {
    id: m
    property string tab: "wifi"
    spacing: 10
    Tabs {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 2
        model: [{ key: "wifi", label: "Wi-Fi", icon: "wifi" }, { key: "bt", label: "Bluetooth", icon: "bluetooth" }, ...(Vpn.installed ? [{ key: "vpn", label: "VPN", icon: "shield" }] : [])]
        current: m.tab
        onPicked: k => m.tab = k
    }
    Loader { width: parent.width; source: ({ wifi: "ConnWifi.qml", bt: "ConnBluetooth.qml", vpn: "ConnVpn.qml" })[m.tab] }
}
