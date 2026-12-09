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
            source: "clock"
            sheetWidth: 312
            fullH: body.implicitHeight + 4
            onDismissed: ShellState.calendar = false

            property int face: 0
            property var pages: [C.shift(new Date().getFullYear(), new Date().getMonth(), 0), null]
            property int dir: 1

            function turn(by: int): void {
                if (!by)
                    return;
                shift += by;
                dir = by > 0 ? 1 : -1;
                const next = 1 - face;
                const p = pages.slice();
                p[next] = shown;
                pages = p;
                face = next;
                go0.stop();
                go1.stop();
                leave0.stop();
                leave1.stop();
                (next ? go1 : go0).start();
                (next ? leave0 : leave1).start();
            }

            onShownChanged: if (!shift) {
                const p = pages.slice();
                p[face] = shown;
                pages = p;
            }

            component Leave: ParallelAnimation {
                id: lv
                property Item grid
                property Item title
                onStarted: {
                    lv.grid.moving = true;
                    lv.title.moving = true;
                }
                onStopped: {
                    lv.grid.moving = false;
                    lv.title.moving = false;
                }
                NumberAnimation { target: lv.grid; property: "opacity"; to: 0; duration: 110; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.exit }
                NumberAnimation { target: lv.grid; property: "dx"; to: -28 * win.dir; duration: 110; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.exit }
                NumberAnimation { target: lv.title; property: "opacity"; to: 0; duration: 110; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.exit }
                NumberAnimation { target: lv.title; property: "dx"; to: -14 * win.dir; duration: 110; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.exit }
            }

            component Arrive: SequentialAnimation {
                id: ar
                property Item grid
                property Item title
                onStopped: {
                    ar.grid.moving = false;
                    ar.title.moving = false;
                }
                ScriptAction {
                    script: {
                        ar.grid.moving = true;
                        ar.title.moving = true;
                        ar.grid.opacity = 0;
                        ar.title.opacity = 0;
                        ar.grid.dx = 28 * win.dir;
                        ar.title.dx = 14 * win.dir;
                    }
                }
                PauseAnimation { duration: 90 }
                ParallelAnimation {
                    NumberAnimation { target: ar.grid; property: "opacity"; to: 1; duration: 320; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.dec }
                    NumberAnimation { target: ar.grid; property: "dx"; to: 0; duration: 320; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.dec }
                    NumberAnimation { target: ar.title; property: "opacity"; to: 1; duration: 320; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.dec }
                    NumberAnimation { target: ar.title; property: "dx"; to: 0; duration: 320; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.dec }
                }
            }

            Leave { id: leave0; grid: grid0; title: title0 }
            Leave { id: leave1; grid: grid1; title: title1 }
            Arrive { id: go0; grid: grid0; title: title0 }
            Arrive { id: go1; grid: grid1; title: title1 }

            component Title: Label {
                property int which
                property real dx
                property bool moving
                layer.enabled: moving
                readonly property var page: win.pages[which]
                x: 14 + dx
                height: 44
                style: Text.Normal
                weight: 560
                opacity: which === 0 ? 1 : 0
                text: page ? C.title(page.year, page.month) : ""
            }

            component Page: Grid {
                id: pg
                property int which
                property real dx
                property bool moving
                readonly property var page: win.pages[which]
                readonly property var cells: page ? C.grid(page.year, page.month, win.today) : []
                layer.enabled: moving
                x: 8 + dx
                y: 24
                columns: 7
                rowSpacing: 2
                opacity: which === 0 ? 1 : 0

                Repeater {
                    model: 42

                    Item {
                        id: cell

                        required property int index
                        readonly property var modelData: pg.cells[index] ?? ({
                                day: "",
                                out: true,
                                today: false
                            })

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
                            enabled: pg.which === win.face
                        }
                    }
                }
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

                        Title {
                            id: title0
                            which: 0
                        }

                        Title {
                            id: title1
                            which: 1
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
                        height: grid0.height + 24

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

                        Page {
                            id: grid0
                            which: 0
                        }

                        Page {
                            id: grid1
                            which: 1
                        }

                        WheelHandler {
                            onWheel: e => win.turn(e.angleDelta.y < 0 ? 1 : -1)
                        }
                    }
                }
            }
        }
    }
}
