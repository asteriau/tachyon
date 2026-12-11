import QtQuick
import qs.common
import qs.core
import qs.services
import qs.widgets

Item {
    id: root

    property bool unread: false
    property real dot: unread ? 1 : 0

    Behavior on dot {
        NumberAnimation {
            duration: 350
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curves.ease
        }
    }

    implicitWidth: row.implicitWidth + 16 + 10 * dot
    implicitHeight: 38

    Shade {
        x: 2
        y: 3
        width: parent.width - 4
        height: 32
        lit: hover.hovered || ShellState.sidebar
    }

    Ink {
        target: netIcon
        x: row.x + netIcon.x
    }

    Ink {
        target: btIcon
        x: row.x + btIcon.x
    }

    Ink {
        target: volIcon
        x: row.x + volIcon.x
    }

    Row {
        id: row
        x: 8
        height: 38
        spacing: 7

        Icon {
            id: netIcon
            y: 7
            width: 16
            height: 20
            name: Net.icon
            color: Net.online ? Theme.c.fg : Theme.c.fg3
        }

        Icon {
            id: btIcon
            y: 7
            width: 16
            height: 20
            visible: Bt.on
            name: "bluetooth"
        }

        Icon {
            id: volIcon
            y: 8
            width: 16
            height: 20
            name: Audio.muted || Audio.volume <= 0 ? "volume_off" : "volume_up"
        }
    }

    Rectangle {
        x: row.x + row.width + 5
        y: 16
        width: 5
        height: 5
        radius: 2.5
        visible: root.dot > 0
        opacity: root.dot
        scale: root.dot
        color: Theme.c.accent
    }

    HoverHandler {
        id: hover
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        onTapped: ShellState.toggle("sidebar")
    }
}
