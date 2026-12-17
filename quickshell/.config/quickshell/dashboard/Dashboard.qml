// The whole scene: layout, popover layer and keyboard. Laid out at 1920x1080 and scaled to the screen.
import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services

Item {
    id: root

    // ── Sockets: swap a widget by changing its file. Modules live in modules/ and never position themselves. ──
    readonly property var sockets: ({
        "clock": "Clock.qml",
        "health": "HealthTile.qml",
        "battery": "Battery.qml", // only shows on laptops
        "workspaces": "Workspaces.qml",
        "camera": "CameraTile.qml",
        "vault": "VaultTile.qml",
        "power": "Power.qml",
        "system.cpu": "Cpu.qml",
        "system.gpu": "Gpu.qml",
        "system.memory": "Memory.qml",
        "system.disks": "Disks.qml",
        "media": "MediaTile.qml",
        "audio-apps": "AppAudio.qml",
        "audio-devices": "AudioDevices.qml",
        "tray": "Tray.qml",
        "processes": "Processes.qml",
        "clipboard": "Clipboard.qml",
        "notifications": "Notifications.qml",
        "connections": "Connections.qml"
    })

    readonly property real factor: Math.min(width / 1920, height / 1080)
    property alias stage: stage

    focus: true
    function focusFirst() { workspaces.module?.focusActive() }

    // Escape acts on release: closing on press would leak the still-held key to the app underneath.
    Keys.onEscapePressed: e => e.accepted = true
    Keys.onReleased: e => {
        if (e.key !== Qt.Key_Escape || e.isAutoRepeat) return
        if (Pop.pinned) Pop.close(); else Dash.close()
        e.accepted = true
    }

    Rectangle { anchors.fill: parent; color: Theme.scrim }
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onClicked: Pop.dismissed ? Pop.dismissed = null : Dash.close() }

    Item {
        id: stage
        width: root.width / root.factor
        height: root.height / root.factor
        scale: root.factor
        transformOrigin: Item.TopLeft

        ColumnLayout {
            anchors { fill: parent; margins: Theme.screenPad }
            spacing: Theme.groupGap

            Item { // A. session
                Layout.fillWidth: true
                Layout.preferredHeight: 72
                Row {
                    spacing: Theme.tileGap
                    Socket { secondary: true; height: 72; file: root.sockets["clock"] }
                    Socket { secondary: true; height: 72; file: root.sockets["health"] }
                    Socket { secondary: true; height: 72; file: root.sockets["battery"] }
                }
                Socket { id: workspaces; secondary: true; anchors.horizontalCenter: parent.horizontalCenter; height: 72; file: root.sockets["workspaces"] }
                Row {
                    anchors.right: parent.right
                    spacing: Theme.tileGap
                    Socket { secondary: true; height: 72; file: root.sockets["camera"] }
                    Socket { secondary: true; height: 72; file: root.sockets["vault"] }
                    Socket { secondary: true; height: 72; file: root.sockets["power"] }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: Theme.groupGap

                ColumnLayout {
                    spacing: Theme.groupGap

                    RowLayout { // B. machine
                        id: machine
                        Layout.fillWidth: true
                        Layout.preferredHeight: 200
                        Layout.maximumHeight: 200
                        spacing: Theme.tileGap
                        uniformCellSizes: true
                        Repeater {
                            model: ["system.cpu", "system.gpu", "system.memory", "system.disks"]
                            Socket { required property string modelData; Layout.fillWidth: true; Layout.fillHeight: true; Layout.preferredWidth: 1; file: root.sockets[modelData] }
                        }
                    }
                    ColumnLayout { // C. sound
                        spacing: Theme.tileGap
                        Socket { Layout.fillWidth: true; file: root.sockets["media"] }
                        RowLayout {
                            spacing: Theme.tileGap
                            uniformCellSizes: true
                            Socket { Layout.fillWidth: true; Layout.fillHeight: true; Layout.preferredWidth: 1; Layout.preferredHeight: 1; file: root.sockets["audio-apps"] }
                            Socket { Layout.fillWidth: true; Layout.fillHeight: true; Layout.preferredWidth: 1; Layout.preferredHeight: 1; file: root.sockets["audio-devices"] }
                        }
                    }
                    RowLayout { // D. background activity
                        Layout.fillWidth: true
                        Layout.preferredHeight: 56
                        Layout.maximumHeight: 56
                        spacing: Theme.groupGap
                        Socket { secondary: true; Layout.fillHeight: true; file: root.sockets["tray"] }
                        Socket { secondary: true; Layout.fillHeight: true; Layout.fillWidth: true; file: root.sockets["processes"] }
                        Socket { secondary: true; Layout.fillHeight: true; Layout.preferredWidth: 440; Layout.maximumWidth: 440; file: root.sockets["clipboard"] }
                    }
                }
                ColumnLayout {
                    Layout.preferredWidth: 420
                    Layout.minimumWidth: 420
                    Layout.maximumWidth: 420
                    spacing: Theme.tileGap
                    Socket { Layout.fillWidth: true; Layout.fillHeight: true; Layout.preferredHeight: 1; file: root.sockets["notifications"] } // E. inbox
                    Socket { Layout.fillWidth: true; file: root.sockets["connections"] }                                                       // F. connections
                }
            }
        }

        // --- popover layer ---
        MouseArea { anchors.fill: parent; visible: Pop.pinned; acceptedButtons: Qt.AllButtons; onPressed: e => { Pop.dismiss(); e.accepted = false } }
        Item {
            id: bubble
            readonly property Item anchor: Pop.anchor
            readonly property real gap: Pop.opts.gap ?? 8
            property point at: Qt.point(0, 0)
            property Item back: null // where focus returns
            visible: body.item !== null && anchor !== null
            width: body.width
            height: body.height
            x: anchor ? Math.max(8, Math.min(stage.width - width - 8, at.x + (Pop.opts.alignRight ? anchor.width - width : 0))) : 0
            y: !anchor ? 0 : (Pop.opts.above || at.y + anchor.height + gap + height > stage.height - 8) ? Math.max(8, at.y - gap - height) : at.y + anchor.height + gap
            onAnchorChanged: if (anchor) at = anchor.mapToItem(stage, 0, 0)

            Shadow { anchors.fill: parent; spec: Pop.opts.hover ? Theme.shadowTooltip : Theme.shadowPopover }
            Rectangle { anchors.fill: parent; radius: Theme.radiusLarge; color: Pop.opts.surface ? Theme.surface : Theme.dialog }
            MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
            HoverHandler { onHoveredChanged: Pop.hovered = hovered }
            Loader {
                id: body
                sourceComponent: Pop.body
                onLoaded: {
                    if (!Pop.pinned) return
                    if (!bubble.back) bubble.back = Pop.anchor
                    const first = item.nextItemInFocusChain(true)
                    let p = first
                    while (p && p !== item) p = p.parent
                    if (p && !item.activeFocus) first.forceActiveFocus(Qt.OtherFocusReason)
                }
            }
            Connections {
                target: Pop
                function onBodyChanged() {
                    if (Pop.body) return
                    const b = bubble.back
                    bubble.back = null
                    if (Dash.open && b) (b.activeFocusOnTab ? b : b.nextItemInFocusChain(true)).forceActiveFocus(Qt.OtherFocusReason)
                }
            }
        }
    }
}
