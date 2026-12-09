import QtQuick
import Quickshell
import qs.common
import qs.core
import qs.widgets
import "cal.js" as C

Scope {
    id: root

    property bool loaded: false

    Connections {
        target: ShellState
        function onCalendarChanged() {
            if (ShellState.calendar)
                root.loaded = true;
            else
                unload.restart();
        }
    }

    Timer {
        id: unload
        interval: 260
        onTriggered: if (!ShellState.calendar) root.loaded = false
    }

    LazyLoader {
        active: root.loaded

        Sheet {
            id: win

            property int shift: 0
            readonly property date today: clock.date
            readonly property var shown: C.shift(today.getFullYear(), today.getMonth(), shift)

            name: "calendar"
            want: ShellState.calendar
            from: 136
            sheetWidth: 312
            fullH: body.implicitHeight + 4
            onDismissed: ShellState.calendar = false

            function turn(by: int): void {
                slide.dir = by;
                shift += by;
                slide.restart();
            }

            SystemClock {
                id: clock
                precision: SystemClock.Hours
            }

            Item {
                anchors.fill: parent
                focus: true
                Keys.onEscapePressed: ShellState.calendar = false
                Keys.onLeftPressed: win.turn(-1)
                Keys.onRightPressed: win.turn(1)

                Column {
                    id: body

                    y: 4
                    width: 312
                    bottomPadding: 8

                    Item {
                        width: parent.width
                        height: 44

                        Label {
                            x: 14
                            height: 44
                            style: Text.Normal
                            weight: 560
                            text: C.title(win.shown.year, win.shown.month)
                        }

                        Row {
                            anchors.right: parent.right
                            anchors.rightMargin: 8
                            y: 4
                            spacing: 2

                            Item {
                                width: back.implicitWidth + 4
                                height: 36
                                opacity: win.shift ? 1 : 0
                                visible: opacity > 0
                                Behavior on opacity { NumberAnimation { duration: 200 } }

                                TextButton {
                                    id: back
                                    y: 4
                                    height: 28
                                    text: "Today"
                                    onPicked: win.turn(-win.shift)
                                }
                            }

                            IconButton {
                                glyph: "chevron_left"
                                onPicked: win.turn(-1)
                            }

                            IconButton {
                                glyph: "chevron_right"
                                onPicked: win.turn(1)
                            }
                        }
                    }

                    Item {
                        id: month

                        width: parent.width
                        height: days.height + 24

                        Row {
                            x: 8

                            Repeater {
                                model: ["M", "T", "W", "T", "F", "S", "S"]

                                Label {
                                    required property string modelData
                                    width: 296 / 7
                                    height: 24
                                    size: 12
                                    style: Text.Normal
                                    color: Theme.c.fg3
                                    horizontalAlignment: Text.AlignHCenter
                                    text: modelData
                                }
                            }
                        }

                        Grid {
                            id: days

                            x: 8
                            y: 24
                            columns: 7
                            rowSpacing: 2

                            transform: Translate {
                                id: nudge
                            }

                            Repeater {
                                model: C.grid(win.shown.year, win.shown.month, win.today)

                                Item {
                                    id: cell

                                    required property var modelData

                                    width: 296 / 7
                                    height: 36

                                    Rectangle {
                                        anchors.fill: parent
                                        radius: 8
                                        color: Theme.c.p3
                                        opacity: cellHover.hovered ? 1 : 0
                                        Behavior on opacity { NumberAnimation { duration: 200 } }
                                    }

                                    Label {
                                        anchors.fill: parent
                                        size: 14
                                        style: Text.Normal
                                        weight: cell.modelData.today ? 560 : 450
                                        horizontalAlignment: Text.AlignHCenter
                                        color: cell.modelData.out ? Theme.c.fg3 : Theme.c.fg
                                        text: cell.modelData.day
                                    }

                                    Rectangle {
                                        visible: cell.modelData.today
                                        x: parent.width / 2 - 2
                                        y: parent.height - 8
                                        width: 4
                                        height: 4
                                        radius: 2
                                        color: Theme.c.accent
                                    }

                                    HoverHandler {
                                        id: cellHover
                                    }
                                }
                            }
                        }

                        WheelHandler {
                            onWheel: e => win.turn(e.angleDelta.y < 0 ? 1 : -1)
                        }

                        ParallelAnimation {
                            id: slide

                            property int dir: 1

                            NumberAnimation { target: nudge; property: "x"; from: 16 * slide.dir; to: 0; duration: 300; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.dec }
                            NumberAnimation { target: days; property: "opacity"; from: 0; to: 1; duration: 220; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.effects }
                        }
                    }
                }
            }
        }
    }
}
