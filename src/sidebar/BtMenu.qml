import QtQuick
import Quickshell.Bluetooth
import qs.services

Column {
    id: root

    readonly property var devices: (Bt.adapter?.devices.values ?? []).filter(d => d.paired || d.connected).sort((a, b) => b.connected - a.connected)

    width: parent?.width ?? 380

    function glyph(d: BluetoothDevice): string {
        const i = d.icon || "";
        if (/headset|headphone|audio/.test(i))
            return "headphones";
        if (/mouse/.test(i))
            return "mouse";
        if (/keyboard/.test(i))
            return "keyboard";
        if (/gaming|joystick/.test(i))
            return "sports_esports";
        if (/phone/.test(i))
            return "smartphone";
        return "bluetooth";
    }

    Off {
        visible: !Bt.on
        what: "Bluetooth"
        onTurnOn: Bt.setEnabled(true)
    }

    Caption {
        visible: Bt.on
        first: true
        text: root.devices.length ? "Devices" : "No paired devices"
    }

    Repeater {
        model: Bt.on ? root.devices : []

        Choice {
            required property BluetoothDevice modelData
            readonly property bool busy2: modelData.state === BluetoothDeviceState.Connecting || modelData.state === BluetoothDeviceState.Disconnecting
            glyph: root.glyph(modelData)
            name: modelData.name || modelData.deviceName
            isSwitch: true
            busy: busy2
            checked: modelData.connected
            note: busy2 ? "Connecting…" : modelData.connected ? "Connected" + (modelData.batteryAvailable ? ", " + Math.round(modelData.battery * 100) + "% battery" : "") : "Not connected"
            onPicked: modelData.connected ? modelData.disconnect() : modelData.connect()
        }
    }
}
