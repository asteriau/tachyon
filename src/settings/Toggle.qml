import QtQuick
import qs.common

Rectangle {
    id: root

    property bool on: false
    signal flip

    width: 42
    height: 24
    radius: 12
    color: on ? Look.c.accent : Theme.light ? Look.c.p3 : Look.c.p4
    border.width: !on && Theme.light ? 1 : 0
    border.color: Look.c.hair

    Behavior on color {
        ColorAnimation {
            duration: 200
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curves.ease
        }
    }

    Rectangle {
        readonly property bool down: tap.pressed
        x: root.on ? (down ? 18 : 22) : 4
        y: 4
        width: down ? 20 : 16
        height: 16
        radius: 8
        color: root.on ? Look.c.ink : Look.c.fg3

        Behavior on x {
            NumberAnimation {
                duration: 400
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Look.spatial
            }
        }
        Behavior on width {
            NumberAnimation {
                duration: 200
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curves.ease
            }
        }
        Behavior on color {
            ColorAnimation {
                duration: 200
            }
        }
    }

    TapHandler {
        id: tap
        cursorShape: Qt.PointingHandCursor
        onTapped: root.flip()
    }
}
