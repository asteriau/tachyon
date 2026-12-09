import QtQuick
import qs.common
import qs.widgets

Item {
    id: root

    required property string name
    required property string onIcon
    required property string offIcon
    required property bool on
    required property string status
    property bool lit

    signal flip
    signal menu

    implicitWidth: 60
    implicitHeight: 70

    readonly property bool hovered: hover.hovered

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: Theme.c.p2
        opacity: hover.hovered || root.lit ? 1 : 0
    }

    component Ease: NumberAnimation {
        duration: 200
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.curves.ease
    }

    component EaseColor: ColorAnimation {
        duration: 200
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.curves.ease
    }

    Item {
        anchors.fill: parent

        Icon {
            x: 18
            y: 15
            width: 24
            height: 24
            size: 24
            fill: root.on ? 1 : 0
            style: Text.Normal
            name: root.on ? root.onIcon : root.offIcon
            color: root.on ? Theme.c.fg : Theme.c.fg2
            Behavior on color { EaseColor {} }
            Behavior on fill { Ease {} }
        }

        Rectangle {
            x: 27
            y: 49
            width: 7
            height: 7
            radius: 3.5
            color: root.on ? Theme.c.accent : Theme.c.dotEmpty
            Behavior on color { EaseColor {} }
        }
    }

    HoverHandler {
        id: hover
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onTapped: (p, button) => button === Qt.RightButton ? root.menu() : root.flip()
    }
}
