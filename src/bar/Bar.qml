import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.common
import qs.core
import qs.services
import "bar.js" as B

PanelWindow {
    id: root

    required property ShellScreen modelData
    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(modelData)

    function span(which: string): var {
        const it = ({
                clock: clock,
                status: status,
                song: song.pill
            })[which];
        if (!it)
            return null;
        const p = it.mapToItem(null, 0, 0);
        return {
            x: p.x,
            w: it.width
        };
    }
    readonly property bool atTop: Config.options.barPos === "top"
    readonly property bool autoHide: Config.options.barHide
    readonly property bool shown: !autoHide || edge.hovered || tray.open || ShellState.sidebar || ShellState.calendar || ShellState.player
    readonly property real barTop: atTop ? 0 : height - 38

    screen: modelData
    Component.onCompleted: ShellState.bars = ShellState.bars.concat([root])
    Component.onDestruction: ShellState.bars = ShellState.bars.filter(b => b !== root)
    anchors.left: true
    anchors.right: true
    anchors.top: atTop
    anchors.bottom: !atTop
    implicitHeight: 38 + 16
    exclusiveZone: autoHide ? 0 : 38
    color: "transparent"
    WlrLayershell.namespace: "tachyon-bar"
    WlrLayershell.layer: WlrLayer.Top

    IdleInhibitor {
        window: root
        enabled: KeepAwake.on && root.modelData === Screens.list.find(s => B.onScreen(s.name, Config.options.barSome, Config.options.barMons))
    }

    mask: Region {
        item: hit
    }

    Item {
        id: hit
        y: root.atTop ? 0 : root.height - height
        width: root.width
        height: root.shown ? 38 : 2
    }

    HoverHandler {
        id: edge
    }

    Item {
        id: bar

        y: root.barTop + (root.shown ? 0 : root.atTop ? -40 : 40)
        width: root.width
        height: 38

        Behavior on y {
            NumberAnimation {
                duration: 300
                easing.type: Easing.BezierSpline
                easing.bezierCurve: root.shown ? Theme.curves.dec : Theme.curves.acc
            }
        }

        RectangularShadow {
            anchors.fill: parent
            offset.y: root.atTop ? 2 : -2
            blur: 14
            color: Theme.light ? Qt.rgba(.08, .08, .08, .12) : Qt.rgba(0, 0, 0, .35)
        }

        Rectangle {
            anchors.fill: parent
            color: Theme.c.bg
        }

        Item {
            id: left
            width: parent.width / 2
            height: 38

            WheelHandler {
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                onWheel: e => Brightness.step(e.angleDelta.y > 0 ? .05 : -.05)
            }

            Workspaces {
                x: 20 - (slot - 13) / 2
                reach: ends.width - 8
                monitor: root.monitor
            }
        }

        Item {
            id: right
            x: parent.width / 2
            width: parent.width / 2
            height: 38

            WheelHandler {
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                onWheel: e => Audio.step(e.angleDelta.y > 0 ? .05 : -.05)
            }

            TapHandler {
                onTapped: p => {
                    const at = song.pill.mapFromItem(right, p.position.x, p.position.y);
                    if (song.visible && at.x >= 0 && at.x <= song.pill.width)
                        return;
                    if (p.position.x < ends.x)
                        ShellState.toggle("sidebar");
                }
            }

            Row {
                id: ends
                anchors.right: parent.right
                anchors.rightMargin: 12
                height: 38

                Tray {
                    id: tray
                    barWindow: root
                    atTop: root.atTop
                }

                Clock {
                    id: clock
                }

                Status {
                    id: status
                    unread: Notifs.unread
                }
            }
        }

        Song {
            id: song
        }

        Rec {
            barWindow: root
            atTop: root.atTop
        }
    }
}
