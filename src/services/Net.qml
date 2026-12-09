pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Networking

Singleton {
    id: root

    property bool enabled: true
    readonly property var devices: Networking.devices.values
    readonly property NetworkDevice wifi: devices.find(d => d.type === DeviceType.Wifi && d.connected) ?? null
    readonly property NetworkDevice wired: devices.find(d => d.type === DeviceType.Wired && d.connected) ?? null
    readonly property bool online: wifi !== null || wired !== null
    readonly property string icon: wifi ? "wifi" : wired ? "lan" : Networking.wifiEnabled && devices.some(d => d.type === DeviceType.Wifi) ? "wifi_off" : "lan"
    readonly property string kind: !enabled ? "Off" : wifi ? (wifi.networks.values.find(n => n.connected)?.name ?? "Wi-Fi") : wired ? "Ethernet" : "Not connected"

    function setEnabled(v: bool): void {
        enabled = v;
        flip.command = ["nmcli", "networking", v ? "on" : "off"];
        flip.running = true;
    }

    Process {
        id: flip
        onExited: check.running = true
    }

    Process {
        id: check
        running: true
        command: ["nmcli", "networking"]
        stdout: StdioCollector {
            onStreamFinished: root.enabled = text.trim() !== "disabled"
        }
    }
}
