import QtQuick
import qs.common
import qs.widgets
import "pages.js" as P

Rectangle {
    id: root

    required property var row
    property real value
    signal pick(real v)

    width: 32 + Math.max(58, out.implicitWidth) + 32
    height: 32
    radius: 10
    color: Look.c.ctl

    component Btn: Rectangle {
        id: b
        property int d
        width: 32
        height: 32
        radius: 10
        color: bh.hovered ? Look.c.ctl : "transparent"

        Icon {
            anchors.centerIn: parent
            name: b.d < 0 ? "remove" : "add"
            size: 18
            color: bh.hovered ? Look.c.fg : Look.c.fg2
        }

        HoverHandler {
            id: bh
            cursorShape: Qt.PointingHandCursor
        }

        TapHandler {
            onTapped: root.pick(P.stepValue(root.value, b.d, root.row.min, root.row.max, root.row.step))
        }
    }

    Btn {
        d: -1
    }

    Row {
        id: out
        anchors.centerIn: parent
        spacing: 2

        Label {
            anchors.verticalCenter: parent.verticalCenter
            size: 14
            weight: 450
            text: P.shown(root.value, root.row.step, root.row.unit)
        }

        Label {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.row.unit !== "" && !(root.row.unit === "min" && root.value === 0)
            size: 13
            color: Look.c.fg3
            text: root.row.unit
        }
    }

    Btn {
        x: parent.width - 32
        d: 1
    }
}
