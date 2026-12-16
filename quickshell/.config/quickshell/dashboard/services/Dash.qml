// Whether the dashboard is on screen. Services poll faster, and level meters listen, only while it is.
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property bool open: false
    function close() { Pop.close(); open = false }
    // For actions whose result appears behind the overlay.
    function closeThen(command) { close(); Quickshell.execDetached(command) }
}
