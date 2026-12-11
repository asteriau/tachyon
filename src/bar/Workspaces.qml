import QtQuick
import Quickshell.Hyprland
import qs.common
import "bar.js" as B

Row {
    id: root

    required property HyprlandMonitor monitor
    property real reach: 0
    readonly property real slot: Config.options.wsShown > 1 ? Math.max(32, (reach - 13) / (Config.options.wsShown - 1)) : 32
    readonly property int active: monitor?.activeWorkspace?.id ?? 1
    readonly property var occupied: Hyprland.workspaces.values.filter(w => w.toplevels.values.length > 0).map(w => w.id)

    function go(id: int): void {
        Hyprland.dispatch(Hyprland.usingLua ? "hl.dsp.focus({workspace = " + id + "})" : "workspace " + id);
    }

    height: 38

    Repeater {
        model: Config.options.wsShown

        Item {
            id: slot

            required property int index
            readonly property int ws: index + 1
            readonly property string state: B.dotState(ws, root.active, root.occupied)
            readonly property bool lit: state === "act" || hover.hovered
            readonly property bool empty: root.occupied.indexOf(ws) === -1

            width: root.slot
            height: 38

            Rectangle {
                anchors.centerIn: parent
                width: 13
                height: 13
                radius: 6.5
                color: !slot.lit ? Theme.c.ws : slot.empty ? Theme.c.red : Theme.c.accent

                Behavior on color {
                    ColorAnimation {
                        duration: 250
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: [.25, .1, .25, 1, 1, 1]
                    }
                }
            }

            HoverHandler {
                id: hover
                cursorShape: Qt.PointingHandCursor
            }

            TapHandler {
                onTapped: root.go(slot.ws)
            }
        }
    }
}
