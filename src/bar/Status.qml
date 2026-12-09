import QtQuick
import qs.common
import qs.core
import qs.services
import qs.widgets

Item {
    id: root

    property bool unread: false

    implicitWidth: row.implicitWidth + 16
    implicitHeight: 38

    Shade {
        y: 3
        width: parent.width
        height: 32
        lit: hover.hovered || ShellState.sidebar
    }

    Row {
        id: row
        x: 8
        height: 38
        spacing: 7

        CapIcon {
            name: Net.icon
            color: Net.online ? Theme.c.fg : Theme.c.fg3
        }

        CapIcon {
            visible: Bt.on
            name: "bluetooth"
        }

        CapIcon {
            name: Audio.muted || Audio.volume <= 0 ? "volume_off" : "volume_up"
        }

        Item {
            visible: root.unread
            width: 3
            height: 38

            Rectangle {
                y: 16
                width: 5
                height: 5
                radius: 2.5
                color: Theme.c.accent
            }
        }
    }

    HoverHandler {
        id: hover
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        onTapped: ShellState.toggle("sidebar")
    }
}
