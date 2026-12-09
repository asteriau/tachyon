import QtQuick
import qs.common

Rectangle {
    property bool lit

    radius: 6
    color: Theme.c.p3
    opacity: lit ? 1 : 0

    Behavior on opacity {
        NumberAnimation {
            duration: 200
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curves.ease
        }
    }
}
