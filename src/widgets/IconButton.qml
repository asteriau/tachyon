import QtQuick
import qs.common

Item {
    id: root

    property string glyph
    property bool pressed

    signal picked

    implicitWidth: 36
    implicitHeight: 36

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: Theme.c.p3
        opacity: hover.hovered ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 120 } }
    }

    Icon {
        anchors.centerIn: parent
        name: root.glyph
        size: 20
        fill: root.pressed ? 1 : 0
        style: Text.Normal
        color: hover.hovered || root.pressed ? Theme.c.fg : Theme.c.fg2
        Behavior on fill { NumberAnimation { duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.ease } }
        Behavior on color { ColorAnimation { duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.ease } }
    }

    HoverHandler {
        id: hover
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        onTapped: root.picked()
    }
}
