import QtQuick
import Quickshell.Hyprland
import qs.common
import "bar.js" as B

Row {
    id: root

    required property HyprlandMonitor monitor
    readonly property int active: monitor?.activeWorkspace?.id ?? 1
    readonly property var occupied: Hyprland.workspaces.values.filter(w => w.toplevels.values.length > 0).map(w => w.id)

    function go(id: int): void {
        Hyprland.dispatch(Hyprland.usingLua ? "hl.dsp.focus({workspace = " + id + "})" : "workspace " + id);
    }

    Repeater {
        model: Config.options.wsShown

        Item {
            id: dot

            required property int index
            readonly property int ws: index + 1
            readonly property string state: B.dotState(ws, root.active, root.occupied)

            width: 17
            height: 38

            Rectangle {
                anchors.centerIn: parent
                width: 7
                height: 7
                radius: 3.5
                color: dot.state === "act" || hover.hovered && dot.state === "occ" ? Theme.c.accent : hover.hovered ? Theme.c.red : dot.state === "occ" ? Theme.c.dotOcc : Theme.c.dotEmpty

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
                onTapped: root.go(dot.ws)
            }
        }
    }
}
