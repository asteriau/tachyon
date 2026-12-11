import QtQuick
import Quickshell
import qs.core
import qs.widgets
import "bar.js" as B

Item {
    id: root

    readonly property var parts: B.clock(clock.date).split(", ")

    implicitWidth: words.implicitWidth + 16
    implicitHeight: 38

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Shade {
        x: 2
        y: 3
        width: parent.width - 4
        height: 32
        lit: hover.hovered || ShellState.calendar
    }

    Ink {
        target: day
        x: words.x + day.x
    }

    Ink {
        target: time
        x: words.x + time.x
    }

    Row {
        id: words
        x: 8
        height: 38
        spacing: 4.2

        Label {
            id: day
            height: 38
            weight: 450
            text: root.parts[0] + ","
        }

        Label {
            id: time
            height: 38
            weight: 450
            text: root.parts[1] ?? ""
        }
    }



    HoverHandler {
        id: hover
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        onTapped: ShellState.toggle("calendar")
    }
}
