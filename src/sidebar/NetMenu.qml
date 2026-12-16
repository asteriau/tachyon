import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Effects
import Quickshell.Io
import Quickshell.Networking
import qs.common
import qs.services
import qs.widgets

Column {
    id: root

    property var asking: null
    readonly property var wired: Net.devices.filter(d => d.type === DeviceType.Wired && d.connected)
    readonly property var wifiDev: Net.devices.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var networks: (wifiDev?.networks.values ?? []).slice().sort((a, b) => (b.connected - a.connected) || (b.known - a.known) || (b.signalStrength - a.signalStrength)).slice(0, 8)

    width: parent?.width ?? 380

    Component.onCompleted: if (wifiDev) wifiDev.scannerEnabled = true
    Component.onDestruction: if (wifiDev) wifiDev.scannerEnabled = false

    function secure(n: var): bool {
        return n.security !== WifiSecurityType.Open && n.security !== WifiSecurityType.Unknown;
    }

    function locked(n: var): bool {
        return secure(n) && !n.known && !n.connected;
    }

    function openCtx(n: var, from: Item, x: real, y: real): void {
        const p = from.mapToItem(layer, x, y);
        const left = p.x + ctx.width > layer.width - 8 ? p.x - ctx.width : p.x;
        const top = p.y + ctx.height > layer.height - 8 ? p.y - ctx.height : p.y;
        ctx.net = n;
        ctx.x = left;
        ctx.y = top;
        ctx.transformOrigin = left < p.x ? (top < p.y ? Item.BottomRight : Item.TopRight) : (top < p.y ? Item.BottomLeft : Item.TopLeft);
        ctxOut.stop();
        ctx.shown = true;
        ctxIn.restart();
        ctx.forceActiveFocus();
    }

    function closeCtx(): void {
        if (!ctx.shown)
            return;
        ctx.shown = false;
        ctxIn.stop();
        ctxOut.restart();
        root.forceActiveFocus();
    }

    function act(what: string): void {
        const n = ctx.net;
        closeCtx();
        if (!n)
            return;
        if (what === "connect") {
            if (locked(n)) {
                asking = n;
            } else {
                asking = null;
                n.connect();
            }
        } else if (what === "disconnect") {
            n.disconnect();
        } else {
            if (asking === n)
                asking = null;
            n.forget();
        }
    }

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
            note: conn.label || " "
            checked: true

            Process {
                id: conn
                property string label
                running: true
                command: ["nmcli", "-g", "GENERAL.CONNECTION", "device", "show", modelData.name]
                stdout: StdioCollector {
                    onStreamFinished: conn.label = text.trim()
                }
            }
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
            readonly property bool typing: root.asking === modelData

            glyph: "wifi"
            locked: root.locked(modelData)
            name: modelData.name
            busy: modelData.stateChanging
            note: busy ? "Connecting…" : modelData.connected ? "Connected" : !root.secure(modelData) ? "Open" : modelData.known ? "Saved" : "Secured"
            checked: modelData.connected
            away: typing
            onPicked: {
                if (busy || modelData.connected)
                    return;
                if (locked) {
                    root.asking = typing ? null : modelData;
                    return;
                }
                root.asking = null;
                modelData.connect();
            }
            onContext: (x, y) => root.openCtx(modelData, row, x, y)

            onTypingChanged: {
                if (typing) {
                    pwOut.stop();
                    pwIn.restart();
                    pw.forceActiveFocus();
                } else {
                    pwIn.stop();
                    pwOut.restart();
                    wipe.restart();
                    if (pw.activeFocus)
                        root.forceActiveFocus();
                }
            }

            Timer {
                id: wipe
                interval: 150
                onTriggered: pw.text = ""
            }

            SequentialAnimation {
                id: pwIn
                PauseAnimation {
                    duration: 60
                }
                NumberAnimation {
                    target: field
                    property: "opacity"
                    to: 1
                    duration: 200
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.curves.effects
                }
            }

            NumberAnimation {
                id: pwOut
                target: field
                property: "opacity"
                to: 0
                duration: 120
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curves.effects
            }

            Item {
                id: field
                x: 46
                width: row.width - 46 - 2
                height: row.height
                opacity: 0
                visible: row.typing || opacity > 0

                TextField {
                    id: pw

                    InputCast {}

                    y: Math.round((parent.height - height) / 2)
                    width: field.width - 6 - go.width
                    height: 32
                    echoMode: TextInput.Password
                    placeholderText: "Password for " + row.modelData.name
                    placeholderTextColor: Theme.c.fg3
                    color: Theme.c.fg
                    font.family: Theme.fontUi
                    font.pixelSize: 14
                    leftPadding: 10
                    rightPadding: 10
                    background: Rectangle {
                        radius: 6
                        color: Theme.c.p3
                    }
                    onAccepted: go.picked()
                    Keys.onEscapePressed: root.asking = null
                }

                TextButton {
                    id: go
                    x: field.width - width
                    y: Math.round((parent.height - height) / 2)
                    text: "Connect"
                    onPicked: {
                        row.modelData.connectWithPsk(pw.text);
                        Qt.callLater(() => root.asking = null);
                    }
                }
            }
        }
    }

    Item {
        id: layer
        parent: root.Window.contentItem
        anchors.fill: parent
        z: 100
        visible: ctx.shown || ctx.opacity > 0

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onPressed: e => {
                root.closeCtx();
                e.accepted = e.button !== Qt.RightButton;
            }
        }

        Item {
            id: ctx

            property var net: null
            property bool shown

            width: 168
            height: items.implicitHeight + 8
            opacity: 0
            Keys.onEscapePressed: root.closeCtx()

            RectangularShadow {
                anchors.fill: parent
                offset.y: 10
                blur: 28
                radius: 10
                color: Qt.rgba(10 / 255, 10 / 255, 10 / 255, .55)
            }

            Rectangle {
                anchors.fill: parent
                radius: 10
                color: Theme.c.p3
            }

            Column {
                id: items
                x: 4
                y: 4
                width: parent.width - 8

                MenuRow {
                    width: parent.width
                    glyph: ctx.net?.connected ? "link_off" : "wifi"
                    label: ctx.net?.connected ? "Disconnect" : "Connect"
                    onPicked: root.act(ctx.net?.connected ? "disconnect" : "connect")
                }

                MenuRow {
                    visible: ctx.net !== null && (ctx.net.known || ctx.net.connected)
                    width: parent.width
                    glyph: "delete"
                    label: "Forget"
                    bad: true
                    onPicked: root.act("forget")
                }
            }

            ParallelAnimation {
                id: ctxIn
                NumberAnimation {
                    target: ctx
                    property: "opacity"
                    from: 0
                    to: 1
                    duration: 200
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.curves.effects
                }
                NumberAnimation {
                    target: ctx
                    property: "scale"
                    from: .94
                    to: 1
                    duration: 200
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.curves.effects
                }
            }

            NumberAnimation {
                id: ctxOut
                target: ctx
                property: "opacity"
                to: 0
                duration: 120
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curves.exit
            }
        }
    }
}
