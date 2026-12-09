import QtQuick
import Quickshell
import qs.core
import qs.widgets
import "bar.js" as B

Item {
    id: root

    implicitWidth: label.implicitWidth + 16
    implicitHeight: 38

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Shade {
        y: 3
        width: parent.width
        height: 32
        lit: hover.hovered || ShellState.calendar
    }

    Label {
        id: label
        x: 8
        height: 38
        text: B.clock(clock.date)
    }

    HoverHandler {
        id: hover
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        onTapped: ShellState.toggle("calendar")
    }
}
