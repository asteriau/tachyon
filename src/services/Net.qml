pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Networking

Singleton {
    readonly property var devices: Networking.devices.values
    readonly property NetworkDevice wifi: devices.find(d => d.type === DeviceType.Wifi && d.connected) ?? null
    readonly property NetworkDevice wired: devices.find(d => d.type === DeviceType.Wired && d.connected) ?? null
    readonly property bool online: wifi !== null || wired !== null
    readonly property string icon: wifi ? "wifi" : wired ? "lan" : Networking.wifiEnabled ? "wifi_off" : "lan"
}
