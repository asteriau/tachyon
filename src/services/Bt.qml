pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Bluetooth

Singleton {
    readonly property bool on: Bluetooth.defaultAdapter?.enabled ?? false
}
