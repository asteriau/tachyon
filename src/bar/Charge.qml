import QtQuick
import qs.common
import qs.services
import qs.widgets

Item {
    id: root

    visible: Battery.present
    implicitWidth: visible ? row.implicitWidth + 16 : 0
    implicitHeight: 38

    Ink {
        target: cell
        x: row.x + cell.x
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

        Cell {
            id: cell
            anchors.verticalCenter: parent.verticalCenter
        }

        Label {
            id: pct
            height: 38
            weight: 450
            text: Battery.level + "%"
            color: Battery.low ? Theme.c.red : Theme.c.fg
        }
    }
}
