// Notification popups, top right. They time out into the dashboard's inbox (services/Notifs.qml).
// Click or swipe left to go to the app, swipe right to dismiss (components/Swipe.qml).
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Services.Notifications
import qs.components
import qs.services

Scope {
    id: root

    // ── Tweak here ───────────────────────────────────────────────────────────
    readonly property int maxVisible: 3            // popups shown at once; older ones wait (timer paused) until a slot frees
    readonly property int defaultTimeout: 6000     // ms, used when the app doesn't request one
    readonly property int cardWidth: 380
    readonly property int marginTop: 10            // offset from the top edge (waybar's zone is already excluded)
    readonly property int marginRight: 10
    readonly property int gap: 8                   // space between popups
    readonly property int bodyLines: 4             // body is elided after this many lines

    // ── Synapsys design tokens (same values as launcher/shell.qml) ──────────────
    readonly property QtObject t: QtObject {
        readonly property color bgSurfaceRaised: "#2c2a25"   // --bg-surface-raised (cards)
        readonly property color bgSurfaceElevated: "#353229" // --bg-surface-elevated (hover)
        readonly property color bgInset: "#1a1813"           // --bg-surface-inset
        readonly property color borderSubtle: Qt.rgba(1, 1, 1, 0.06)
        readonly property color borderDefault: Qt.rgba(1, 1, 1, 0.10)
        readonly property color fillSubtle: Qt.rgba(1, 1, 1, 0.05)
        readonly property color fillHover: Qt.rgba(1, 1, 1, 0.10)
        readonly property color textPrimary: "#f1f1f5"
        readonly property color textSecondary: "#a8a8b5"
        readonly property color textMuted: "#6d6d80"         // --text-tertiary
        readonly property color accent: "#4845ff"            // --accent-500
        readonly property color accentHover: "#6a67ff"       // --accent-400
        readonly property color warning: "#f59e0b"           // --status-warning (critical stripe)
        readonly property color warningText: "#fbbf24"       // --warning-400 (critical title/meta)
        readonly property color warningSurface: Qt.tint(bgSurfaceRaised, Qt.rgba(245 / 255, 158 / 255, 11 / 255, 0.06)) // a lighter --status-warning-bg over the card
        readonly property string sans: Qt.fontFamilies().includes("Inter") ? "Inter" : "DejaVu Sans"
        readonly property string mono: "JetBrainsMono Nerd Font"  // the installed JetBrains Mono build
        readonly property int radiusControl: 6               // --radius-sm
        readonly property int radiusCard: 10
        readonly property int durFast: 160                   // --dur-fast
    }
    // ─────────────────────────────────────────────────────────────────────────

    function ago(ms: real): string {
        const m = Math.floor(ms / 60000);
        return m < 1 ? "now" : m < 60 ? m + "m" : Math.floor(m / 60) + "h";
    }

    property real now: Date.now()
    Timer {
        interval: 30000
        repeat: true
        running: popup.visible
        triggeredOnStart: true
        onTriggered: root.now = Date.now()
    }

    PanelWindow {
        id: popup

        screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
        visible: Notifs.popups.length > 0
        color: "transparent"
        anchors { top: true; right: true }
        margins { top: root.marginTop; right: root.marginRight }
        exclusiveZone: 0
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "notifications"
        // Extra transparent room on the left so a card dragged left stays visible; only the cards take input.
        implicitWidth: root.cardWidth * 1.5
        implicitHeight: Math.max(1, list.contentHeight)
        mask: Region { item: list }

        HoverHandler { id: hover }

        ListView {
            id: list
            anchors { top: parent.top; bottom: parent.bottom; right: parent.right }
            width: root.cardWidth
            model: ScriptModel { values: Notifs.popups }
            verticalLayoutDirection: ListView.BottomToTop   // newest at the top
            interactive: false
            delegate: NotificationCard {}
        }
    }

    component NotificationCard: Item {
        id: card

        required property Notification modelData
        required property int index
        readonly property Notification n: modelData
        readonly property bool shown: list.count - 1 - index < root.maxVisible   // newest maxVisible only
        readonly property bool critical: n?.urgency === NotificationUrgency.Critical
        readonly property bool low: n?.urgency === NotificationUrgency.Low
        readonly property int timeout: n?.expireTimeout > 0 ? n.expireTimeout : (n?.expireTimeout === 0 ? 0 : root.defaultTimeout)   // ms; 0 = never
        readonly property bool canOpen: Notifs.canOpen(n)
        readonly property var buttons: Notifs.buttons(n)
        readonly property string icon: Notifs.icon(n)
        readonly property real born: Notifs.time(n)

        width: ListView.view.width
        height: shown ? body.height + (index < list.count - 1 ? root.gap : 0) : 0
        visible: shown

        Swipe {
            id: swipe
            surface: body
            canOpen: card.canOpen
            onDismissed: if (card.n?.tracked) card.n.dismiss()
            onOpened: if (card.n?.tracked) Notifs.open(card.n)
        }

        // Expire after `timeout`; stopped while hovered or waiting for a free slot (restarts in full).
        Timer {
            interval: card.timeout
            running: card.timeout > 0 && !card.critical && card.shown && !hover.hovered && swipe.dx === 0
            onTriggered: Notifs.hide(card.n) // stays in the dashboard
        }

        Rectangle {
            id: body
            anchors.bottom: parent.bottom
            x: swipe.dx
            width: parent.width
            height: content.height + 24
            opacity: swipe.fade
            radius: root.t.radiusCard
            color: card.critical ? root.t.warningSurface : cardHover.hovered ? root.t.bgSurfaceElevated : root.t.bgSurfaceRaised
            border.color: root.t.borderSubtle

            HoverHandler {
                id: cardHover
                cursorShape: card.canOpen ? Qt.PointingHandCursor : Qt.ArrowCursor
            }

            // Left click goes to the app; right click (or left with nowhere to go) dismisses.
            // A drag past the threshold cancels the tap, so a swipe never also clicks.
            TapHandler {
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                enabled: !swipe.leaving
                onTapped: (point, button) => {
                    if (button === Qt.LeftButton && card.canOpen) Notifs.open(card.n);
                    else card.n.dismiss();
                }
            }

            // Calm warm stripe for notifications that need attention.
            Rectangle {
                visible: card.critical
                x: 0
                anchors { top: parent.top; bottom: parent.bottom; margins: 12 }
                width: 3
                radius: 1.5
                color: root.t.warning
            }

            Item {
                id: content
                x: 12; y: 12
                width: parent.width - 24
                height: Math.max(appIcon.height, textColumn.height)

                // App icon: small and level with the app-name line.
                ClippingRectangle {
                    id: appIcon
                    width: 20; height: 20
                    radius: 4
                    color: root.t.bgInset

                    Image {
                        id: iconImage
                        anchors.fill: parent
                        source: card.icon
                        sourceSize { width: 40; height: 40 }
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        visible: status === Image.Ready
                    }
                    Text {
                        anchors.centerIn: parent
                        visible: iconImage.status !== Image.Ready
                        text: (card.n?.appName || card.n?.summary || "?").charAt(0).toUpperCase()
                        color: root.t.textSecondary
                        font { family: root.t.mono; pixelSize: 11; weight: Font.Medium }
                    }
                }

                Column {
                    id: textColumn
                    x: appIcon.width + 10
                    width: parent.width - x
                    spacing: 2

                    Item {
                        width: parent.width
                        height: appIcon.height

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - meta.width - 8
                            text: card.n?.appName || "Notification"
                            color: card.critical ? root.t.warningText : root.t.textMuted
                            elide: Text.ElideRight
                            font { family: root.t.mono; pixelSize: 11; capitalization: Font.AllUppercase; letterSpacing: 0.8 }
                        }
                        // Relative time; turns into a close button while the card is hovered.
                        Text {
                            id: meta
                            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                            text: cardHover.hovered ? "×" : root.ago(root.now - card.born)
                            color: closeMouse.containsMouse ? root.t.textPrimary : root.t.textMuted
                            font { family: cardHover.hovered ? root.t.sans : root.t.mono; pixelSize: cardHover.hovered ? 16 : 11 }
                            MouseArea {
                                id: closeMouse
                                anchors { fill: parent; margins: -6 }
                                enabled: cardHover.hovered
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: card.n.dismiss()
                            }
                        }
                    }

                    Text {
                        width: parent.width
                        visible: text.length > 0
                        text: card.n?.summary ?? ""
                        textFormat: Text.PlainText
                        color: card.critical ? root.t.warningText : card.low ? root.t.textSecondary : root.t.textPrimary
                        elide: Text.ElideRight
                        maximumLineCount: 2
                        wrapMode: Text.Wrap
                        lineHeight: 1.2
                        font { family: root.t.sans; pixelSize: 14; weight: Font.DemiBold }
                    }
                    Text {
                        width: parent.width
                        visible: text.length > 0
                        text: Notifs.body(card.n)
                        textFormat: Text.StyledText
                        color: card.low ? root.t.textMuted : root.t.textSecondary
                        elide: Text.ElideRight
                        maximumLineCount: root.bodyLines
                        wrapMode: Text.Wrap
                        lineHeight: 1.3
                        font { family: root.t.sans; pixelSize: 13 }
                    }

                    Flow {
                        width: parent.width
                        visible: card.buttons.length > 0
                        topPadding: 8
                        spacing: 6

                        Repeater {
                            model: card.buttons
                            // First action is the primary (accent) one; the rest are quiet.
                            delegate: Rectangle {
                                id: actionButton
                                required property var modelData
                                required property int index
                                readonly property bool primary: index === 0
                                width: Math.min(label.implicitWidth + 24, textColumn.width)
                                height: 28
                                radius: root.t.radiusControl
                                color: primary ? (actionMouse.containsMouse ? root.t.accentHover : root.t.accent)
                                    : (actionMouse.containsMouse ? root.t.fillHover : root.t.fillSubtle)
                                border.color: primary ? "transparent" : root.t.borderDefault

                                Text {
                                    id: label
                                    anchors.centerIn: parent
                                    width: Math.min(implicitWidth, parent.width - 24)
                                    text: actionButton.modelData.text
                                    elide: Text.ElideRight
                                    color: actionButton.primary ? "#ffffff" : root.t.textPrimary
                                    font { family: root.t.sans; pixelSize: 13; weight: Font.Medium }
                                }
                                MouseArea {
                                    id: actionMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Notifs.invoke(card.n, actionButton.modelData)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
