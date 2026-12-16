import QtQuick
import qs.common
import qs.services

Item {
    implicitWidth: 21 + 2 + 3
    implicitHeight: 11

    Cast {
        source: body
    }

    Item {
        id: body
        width: 24
        height: 11

        Rectangle {
            width: 21
            height: 11
            radius: 3.5
            color: "transparent"
            border.width: 1.5
            border.color: Theme.c.fg2

            Rectangle {
                x: 2.5
                y: 2.5
                height: 6
                radius: 1.5
                width: 16 * Math.max(0, Math.min(100, Battery.level)) / 100
                color: Battery.charging ? Theme.c.green : Battery.low ? Theme.c.red : Theme.c.fg
            }
        }

        Rectangle {
            x: 22
            y: 3.5
            width: 2
            height: 4
            radius: 1
            color: Theme.c.fg2
        }
    }

    Icon {
        visible: Battery.charging
        width: 21
        height: 11
        size: 13
        fill: 1
        name: "bolt"
    }
}
