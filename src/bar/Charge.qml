import QtQuick
import qs.common
import qs.services
import qs.widgets

Item {
    id: root

    readonly property bool low: !Battery.charging && Battery.level <= 15

    visible: Battery.present
    implicitWidth: visible ? row.implicitWidth + 16 : 0
    implicitHeight: 38

    Shade {
        x: 2
        y: 3
        width: parent.width - 4
        height: 32
        lit: hover.hovered
    }

    Ink {
        target: pct
        x: row.x + pct.x
    }

    Row {
        id: row
        x: 8
        height: 38
        spacing: 7

        Item {
            anchors.verticalCenter: parent.verticalCenter
            width: 21 + 2 + 3
            height: 11

            Rectangle {
                width: 21
                height: 11
                radius: 3.5
                color: "transparent"
                border.width: 1.5
                border.color: root.low ? Theme.c.red : Theme.c.fg2

                Rectangle {
                    x: 2.5
                    y: 2.5
                    height: 6
                    radius: 1.5
                    width: 16 * Math.max(0, Math.min(100, Battery.level)) / 100
                    color: Battery.charging ? Theme.c.green : root.low ? Theme.c.red : Theme.c.fg
                }
            }

            Rectangle {
                x: 22
                y: 3.5
                width: 2
                height: 4
                radius: 1
                color: root.low ? Theme.c.red : Theme.c.fg2
            }
        }

        Label {
            id: pct
            height: 38
            weight: 450
            text: Battery.level + "%"
            color: root.low ? Theme.c.red : Theme.c.fg
        }
    }

    HoverHandler {
        id: hover
    }
}
