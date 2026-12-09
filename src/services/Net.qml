pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Networking

Singleton {
    id: root

    readonly property var devices: Networking.devices.values
    readonly property NetworkDevice wifi: devices.find(d => d.type === DeviceType.Wifi && d.connected) ?? null
    readonly property NetworkDevice wired: devices.find(d => d.type === DeviceType.Wired && d.connected) ?? null
    readonly property bool online: wifi !== null || wired !== null
    readonly property string icon: wifi ? "wifi" : wired ? "lan" : Networking.wifiEnabled ? "wifi_off" : "lan"
    readonly property string kind: wifi ? (wifi.networks.values.find(n => n.connected)?.name ?? "Wi-Fi") : wired ? "Ethernet" : "Off"

    function setEnabled(v: bool): void {
        Quickshell.execDetached(["nmcli", "networking", v ? "on" : "off"]);
    }
}
