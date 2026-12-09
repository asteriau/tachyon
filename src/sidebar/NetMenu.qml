import QtQuick
import QtQuick.Controls.Basic
import Quickshell.Networking
import qs.common
import qs.services
import qs.widgets

Column {
    id: root

    property var asking: null
    readonly property var wired: Net.devices.filter(d => d.type === DeviceType.Wired)
    readonly property var wifiDev: Net.devices.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var networks: (wifiDev?.networks.values ?? []).slice().sort((a, b) => (b.connected - a.connected) || (b.known - a.known) || (b.signalStrength - a.signalStrength)).slice(0, 8)

    width: parent?.width ?? 380

    Component.onCompleted: if (wifiDev) wifiDev.scannerEnabled = true
    Component.onDestruction: if (wifiDev) wifiDev.scannerEnabled = false

    Off {
        visible: !Net.enabled
        what: "Networking"
        onTurnOn: Net.setEnabled(true)
    }

    Caption {
        visible: Net.enabled && root.wired.length > 0
        first: true
        text: "Wired"
    }

    Repeater {
        model: Net.enabled ? root.wired : []

        Choice {
            required property var modelData
            glyph: "lan"
            name: "Ethernet"
            note: modelData.connected ? "Connected" : "Not connected"
            checked: modelData.connected
            onPicked: if (modelData.connected) modelData.disconnect(); else modelData.networks.values[0]?.connect()
        }
    }

    Caption {
        visible: Net.enabled && root.wifiDev !== null
        first: root.wired.length === 0
        text: "Wi-Fi"
    }

    Repeater {
        model: Net.enabled ? root.networks : []

        Choice {
            id: row

            required property var modelData
            readonly property bool secure: modelData.security !== WifiSecurityType.Open && modelData.security !== WifiSecurityType.Unknown
            readonly property bool typing: root.asking === modelData

            glyph: "wifi"
            locked: secure && !modelData.known && !modelData.connected
            name: modelData.name
            busy: modelData.stateChanging
            note: busy ? "Connecting…" : modelData.connected ? "Connected" : !secure ? "Open" : modelData.known ? "Saved" : "Secured"
            checked: modelData.connected
            opacity: 1
            onPicked: {
                if (modelData.connected)
                    return;
                if (locked) {
                    root.asking = modelData;
                    return;
                }
                root.asking = null;
                modelData.connect();
            }

            Rectangle {
                anchors.fill: parent
                anchors.leftMargin: 44
                color: Theme.c.bg
                opacity: row.typing ? 1 : 0
                visible: opacity > 0
                Behavior on opacity { NumberAnimation { duration: row.typing ? 200 : 120; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.effects } }

                Row {
                    x: 2
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 6

                    TextField {
                        id: pw
                        width: 380 - 46 - 2 - 6 - go.width - 4
                        height: 32
                        echoMode: TextInput.Password
                        placeholderText: "Password for " + row.modelData.name
                        placeholderTextColor: Theme.c.fg3
                        color: Theme.c.fg
                        font.family: Theme.fontUi
                        font.pixelSize: 14
                        leftPadding: 10
                        background: Rectangle {
                            radius: 6
                            color: Theme.c.p3
                        }
                        onAccepted: go.picked()
                        Keys.onEscapePressed: root.asking = null
                    }

                    TextButton {
                        id: go
                        y: -2
                        text: "Connect"
                        onPicked: {
                            row.modelData.connectWithPsk(pw.text);
                            pw.text = "";
                            root.asking = null;
                        }
                    }
                }
            }

            onTypingChanged: if (typing) pw.forceActiveFocus()
        }
    }
}
