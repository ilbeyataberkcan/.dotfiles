import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components
import qs.services

Column {
    id: m
    width: parent?.width ?? 0
    spacing: 10
    readonly property real peak: Math.max(50000, ...Sys.downHistory, ...Sys.upHistory)
    readonly property bool linked: Wifi.current !== null || Wifi.wired !== null || !!Wifi.busy
    Component.onCompleted: Wifi.watched = true
    Component.onDestruction: Wifi.watched = false

    RowLayout {
        width: parent.width
        spacing: 12
        Well { icon: "wifi"; lit: Wifi.current !== null }
        Column {
            Layout.fillWidth: true
            spacing: 1
            Btn { // the network's name opens the list
                id: pick
                kind: "row"
                x: -6
                width: Math.min(implicitWidth, parent.width + 6)
                pad: 6; implicitHeight: 24
                enabled: Wifi.on && Wifi.device !== null
                opacity: 1
                Accessible.name: "Networks: " + title.text
                onClicked: Pop.toggle(pick, networks, { above: true, gap: 6 })
                contentItem: RowLayout {
                    spacing: 6
                    Txt { id: title; Layout.fillWidth: true; Layout.leftMargin: 6; text: !Wifi.device ? "No Wi-Fi adapter" : Wifi.busy ? `Connecting to ${Wifi.busy}…` : Wifi.current?.name ?? (Wifi.on ? "Choose a network" : "Wi-Fi is off"); size: Theme.titleSize; weight: Font.DemiBold }
                    Icon { Layout.rightMargin: 6; visible: pick.enabled; name: "down"; size: 12; stroke: 2.4; color: Theme.textSecondary }
                }
                implicitWidth: contentItem.implicitWidth
            }
            Item {
                width: parent.width; height: 15
                HoverHandler { id: hover }
                readonly property bool address: hover.hovered && !!Wifi.ip && !Wifi.error
                Mono { width: parent.width; opacity: parent.address ? 0 : 1; Behavior on opacity { NumberAnimation { duration: Theme.medium } }
                    color: Wifi.error ? Theme.warning : Theme.textSecondary
                    text: Wifi.error ? `${Wifi.errorFor}: ${Wifi.error.toLowerCase()}` : Wifi.current ? [Wifi.band, Wifi.online ? "Online" : "No internet"].filter(s => s).join(" · ") : Wifi.wired ? "Wired" : "" }
                Mono { width: parent.width; opacity: parent.address ? 1 : 0; color: Theme.text; Behavior on opacity { NumberAnimation { duration: Theme.medium } } text: `${Wifi.ip} · ${Wifi.device?.name ?? ""}` }
            }
        }
        Toggle { visible: Wifi.device !== null; on: Wifi.on; label: "Wi-Fi"; onClicked: Wifi.setRadio(!Wifi.on) }
    }

    RowLayout {
        visible: m.linked
        width: parent.width
        spacing: 0
        Speed { label: "Download"; bytes: Sys.down }
        Speed { label: "Upload"; bytes: Sys.up; dashed: true }
    }
    Spark { visible: m.linked; width: parent.width; height: 72; values: Sys.downHistory; second: Sys.upHistory; max: m.peak; label: `Traffic, last 60 seconds, peak ${Fmt.rate(m.peak)}` }
    RowLayout {
        visible: Wifi.current !== null || !!Wifi.busy
        width: parent.width
        spacing: 0
        Cell { label: "Signal"; value: Wifi.signalWord; detail: Wifi.dbm ? Wifi.dbm + " dBm" : ""; poor: Wifi.dbm < -75 }
        Cell { label: "Link speed"; value: Wifi.linkSpeed ? Wifi.linkSpeed + " Mb/s" : "–" }
        Cell { label: "Router"; value: Wifi.ping < 0 ? "–" : (Wifi.ping < 10 ? Wifi.ping.toFixed(1) : Math.round(Wifi.ping)) + " ms"; detail: Wifi.loss > 0 && Wifi.ping >= 0 ? Wifi.loss + "% lost" : ""; poor: Wifi.ping > 50 || Wifi.ping >= 0 && Wifi.loss > 0 }
    }
    Txt { visible: !Wifi.on; width: parent.width; topPadding: 18; bottomPadding: 18; horizontalAlignment: Text.AlignHCenter; text: Wifi.wired ? "Wi-Fi is off. Wired stays connected." : "Wi-Fi is off."; color: Theme.textSecondary }

    component Speed: Column {
        id: sp
        property alias label: name.text
        property real bytes
        property bool dashed // matches its line in the graph
        readonly property var parts: Fmt.rate(bytes).split(" ")
        Layout.fillWidth: true
        Layout.preferredWidth: 1
        Row {
            spacing: 6
            Row { anchors.verticalCenter: parent.verticalCenter; spacing: 2; Repeater { model: sp.dashed ? 2 : 1; Rectangle { width: sp.dashed ? 5 : 12; height: 2; color: sp.dashed ? Theme.textMuted : Theme.textSecondary } } }
            Mono { id: name; size: Theme.micro }
        }
        Row {
            spacing: 4
            Txt { id: figure; text: sp.parts[0]; size: 24; weight: Font.Light; font.family: Theme.display }
            Txt { anchors.baseline: figure.baseline; text: sp.parts[1]; size: 12; color: Theme.textSecondary }
        }
    }
    component Cell: Column {
        id: cell
        property alias label: name.text
        property string value
        property string detail
        property bool poor
        Layout.fillWidth: true
        Layout.preferredWidth: 1
        spacing: 2
        Mono { id: name; size: Theme.micro }
        Row {
            spacing: 5
            Txt { id: figure; text: cell.value; weight: Font.Medium; color: cell.poor ? Theme.warning : Theme.text }
            Mono { anchors.baseline: figure.baseline; visible: !!text; text: cell.detail; size: Theme.micro; color: cell.poor ? Theme.warning : Theme.textSecondary }
        }
    }

    Component {
        id: networks
        Column {
            id: list
            width: 360 // ends at the tile's right edge
            padding: 12
            spacing: 6
            readonly property real inner: width - 24
            property string joining
            Connections {
                target: Wifi
                function onBusyChanged() { if (Wifi.busy) list.joining = Wifi.busy }
                function onCurrentChanged() { if (list.joining && Wifi.current?.name === list.joining) Pop.close() } // joined: the list has done its job
            }
            Component.onDestruction: { Wifi.asking = ""; Wifi.scan = "idle" }
            ProbeHeader { width: list.inner; title: "Your networks"; check: Wifi.check; checked: Wifi.checked; onAgain: Wifi.probe() }
            Column {
                width: list.inner
                spacing: 2
                Repeater { model: Wifi.recent; NetRow { required property string modelData; ssid: modelData; known: true } }
            }
            Btn { visible: Wifi.scan === "idle"; implicitHeight: 28; pad: 8; iconName: "search"; iconSize: 13; text: "Show available networks"; onClicked: Wifi.scanOthers() }
            Column {
                visible: Wifi.scan !== "idle"
                width: list.inner
                spacing: 2
                RowLayout {
                    width: parent.width
                    SectionLabel { Layout.fillWidth: true; text: "Available networks" }
                    Spinner { visible: Wifi.scan === "scanning" }
                    Btn { implicitHeight: 22; pad: 6; text: "Hide"; size: 11; onClicked: { Wifi.scan = "idle"; Wifi.asking = "" } }
                }
                Txt { visible: Wifi.others.length === 0; leftPadding: 8; text: Wifi.scan === "scanning" ? "Scanning…" : "None found"; size: 12; color: Theme.textSecondary }
                Scroller {
                    width: parent.width
                    height: Math.min(contentHeight, 286) // eight rows; more scroll
                    spacing: 2
                    Repeater { model: ScriptModel { values: Wifi.others } NetRow { required property string modelData; ssid: modelData; width: parent.width } }
                }
            }
        }
    }

    component NetRow: Column {
        id: r
        property string ssid
        property bool known
        readonly property var net: Wifi.net(ssid)
        readonly property bool connected: net?.connected ?? false
        readonly property bool busy: Wifi.busy === ssid
        readonly property var seen: Wifi.found[ssid] ?? null
        readonly property bool here: connected || seen !== null
        readonly property real strength: net?.signalStrength ?? seen?.strength ?? 0
        readonly property bool actions: known && !busy && (over.hovered || row.visualFocus || activeFocus)
        readonly property bool gone: known && !here && Wifi.checked
        width: parent?.width ?? 0
        HoverHandler { id: over }
        Btn {
            id: row
            kind: "row"
            width: parent.width
            implicitHeight: 34
            enabled: r.here && (r.known || !r.seen?.enterprise)
            opacity: r.gone ? Theme.unavailableOpacity : 1
            Accessible.name: `${r.ssid}, ${status.text}`
            pointer: !r.connected
            onClicked: if (!r.connected) Wifi.asking === r.ssid && !r.busy ? Wifi.asking = "" : Wifi.connectTo(r.ssid, "")
            contentItem: RowLayout {
                spacing: 10
                Item { Layout.preferredWidth: -2 }
                Row {
                    spacing: 1.3
                    Repeater {
                        model: 4
                        Rectangle { required property int index; anchors.bottom: parent.bottom; width: 3; height: [4, 7, 10, 14][index]; radius: 1; color: (r.here ? r.strength : 0) > [0.05, 0.3, 0.5, 0.7][index] ? Theme.text : Theme.off }
                    }
                }
                Txt { text: r.ssid; weight: r.connected ? Font.DemiBold : Font.Normal; Layout.maximumWidth: 210 }
                Icon { visible: !r.known && (r.seen?.secured ?? false); name: "lock"; size: 11; stroke: 2.4 }
                Item { Layout.fillWidth: true }
                Spinner { visible: r.busy }
                Mono {
                    id: status
                    visible: !(r.actions && r.net !== null)
                    color: failed ? Theme.warning : Theme.textSecondary
                    readonly property bool failed: !r.busy && !r.connected && !!Wifi.error && Wifi.errorFor === r.ssid && !Wifi.asking
                    text: r.busy ? "Connecting…" : r.connected ? "Connected" : failed ? Wifi.error : !r.known && r.seen?.enterprise ? "Needs a login" : r.here ? (r.known ? "Available" : "") : r.gone ? "Not in range" : "Checking…"
                }
                Btn { visible: r.actions && r.connected; implicitHeight: 24; pad: 6; text: "Disconnect"; size: 11; Accessible.name: "Disconnect from " + r.ssid; onClicked: r.net.disconnect() }
                Btn { visible: r.actions && r.net !== null; implicitHeight: 24; pad: 6; text: "Forget"; size: 11; Accessible.name: "Forget " + r.ssid; onClicked: Wifi.forget(r.ssid) }
                Btn { visible: r.busy; implicitHeight: 24; pad: 6; text: "Cancel"; size: 11; Accessible.name: "Cancel connecting to " + r.ssid; onClicked: Wifi.cancel() }
                Item { Layout.preferredWidth: -2 }
            }
        }
        Loader {
            active: Wifi.asking === r.ssid
            visible: active
            width: parent.width
            sourceComponent: Column {
                id: form
                property bool show: false
                function submit() { if (pw.text.length >= 8) Wifi.connectTo(r.ssid, pw.text) }
                leftPadding: 34; rightPadding: 8; topPadding: 6; bottomPadding: 10
                spacing: 8
                Txt { width: parent.width - 42; text: Wifi.error ? `${Wifi.error}. Check the password and try again.` : `Enter the password for ${r.ssid}`; size: 11; color: Wifi.error ? Theme.warning : Theme.textSecondary }
                Row {
                    spacing: 6
                    Field {
                        id: pw
                        width: form.width - 42 - join.width - cancel.width - 12
                        rightPadding: 34
                        placeholderText: "Wi-Fi password"
                        echoMode: form.show ? TextInput.Normal : TextInput.Password
                        inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText
                        maximumLength: 63
                        enabled: !r.busy
                        Accessible.name: "Password for " + r.ssid
                        onAccepted: form.submit()
                        Component.onCompleted: forceActiveFocus()
                        onEnabledChanged: if (enabled) { forceActiveFocus(); selectAll() } // back after a failed try
                        Btn { anchors { right: parent.right; rightMargin: 2; verticalCenter: parent.verticalCenter } implicitWidth: 28; implicitHeight: 28; pad: 0; iconName: "eye"; iconSize: 15; fg: form.show ? Theme.text : Theme.textSecondary; Accessible.name: form.show ? "Hide password" : "Show password"; onClicked: form.show = !form.show }
                    }
                    Btn { id: join; kind: "primary"; implicitHeight: 32; pad: 12; text: "Connect"; enabled: pw.text.length >= 8 && !r.busy; onClicked: form.submit() }
                    Btn { id: cancel; visible: !r.busy; implicitHeight: 32; pad: 8; text: "Cancel"; onClicked: { Wifi.asking = ""; Wifi.error = "" } }
                }
            }
        }
    }
}
