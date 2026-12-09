pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Bluetooth

Singleton {
    readonly property BluetoothAdapter adapter: Bluetooth.defaultAdapter
    readonly property bool on: adapter?.enabled ?? false

    function setEnabled(v: bool): void {
        if (adapter)
            adapter.enabled = v;
    }
}
