import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.common

Item {
    id: root

    required property var screen
    property bool shown: false
    readonly property bool ready: cap.hasContent

    ScreencopyView {
        id: cap
        anchors.fill: parent
        captureSource: root.screen
        live: false
        paintCursor: false
        visible: false
    }

    Blur {
        anchors.fill: parent
        source: cap
        radius: 28
        sat: 0.9
        opacity: root.shown && root.ready ? 1 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: root.shown ? 300 : 160
                easing.type: Easing.BezierSpline
                easing.bezierCurve: root.shown ? Theme.curves.ease : Theme.curves.acc
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.alpha(Theme.c.bg, 0.62)
        opacity: root.shown && root.ready ? 1 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: root.shown ? 220 : 160
                easing.type: Easing.BezierSpline
                easing.bezierCurve: root.shown ? Theme.curves.ease : Theme.curves.acc
            }
        }
    }
}
