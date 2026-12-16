// Bitwarden's lock state, read from its own tray menu: "Lock vault" is greyed out while the vault is locked.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.SystemTray

Singleton {
    id: vault
    readonly property var item: SystemTray.items.values.find(i => i.tooltipTitle === "Bitwarden" || i.title === "Bitwarden") ?? null
    readonly property var lockEntry: opener.children.values.find(e => /^lock/i.test(e.text)) ?? null
    readonly property bool running: item !== null
    readonly property bool known: lockEntry !== null
    readonly property bool locked: known && !lockEntry.enabled
    function lock() { if (known && !locked) lockEntry.triggered() }
    QsMenuOpener { id: opener; menu: vault.item?.menu ?? null }
}
