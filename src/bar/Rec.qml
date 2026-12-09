import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.common
import qs.core
import qs.services
import qs.widgets

Item {
    id: root

    required property var barWindow
    required property bool atTop
    readonly property string song: Players.active?.trackTitle ?? ""
    readonly property string artist: Players.active?.trackArtist ?? ""
    property bool open: false

    width: parent.width
    height: 38
    visible: opacity > 0
    opacity: Recorder.active ? 1 : 0

    Behavior on opacity {
        NumberAnimation {
            duration: 220
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curves.ease
        }
    }

    Row {
        id: line
        anchors.centerIn: parent
        height: 38

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: String.fromCodePoint(0xf679)
            size: 18
            color: Theme.c.red
        }

        Label {
            anchors.verticalCenter: parent.verticalCenter
            leftPadding: 10
            weight: 450
            text: "Recording " + Math.floor(Recorder.secs / 60) + ":" + String(Recorder.secs % 60).padStart(2, "0")
        }

        Label {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.song !== ""
            leftPadding: 10
            size: 14
            color: Theme.c.fg3
            text: "+1"
        }

        HoverHandler {
            id: hover
            cursorShape: Qt.PointingHandCursor
            onHoveredChanged: {
                if (hovered && root.song)
                    root.open = true;
                else if (!hovered)
                    closer.restart();
            }
        }

        TapHandler {
            onTapped: Recorder.stop()
        }
    }

    Timer {
        id: closer
        interval: 120
        onTriggered: if (!hover.hovered && !stackHover.hovered) root.open = false
    }

    PopupWindow {
        id: pop
        anchor.window: root.barWindow
        anchor.rect.x: root.barWindow.contentItem.mapFromItem(line, line.width / 2, 0).x - width / 2
        anchor.rect.y: root.atTop ? root.barWindow.barTop + 38 : root.barWindow.barTop - height
        implicitWidth: 300 + 36
        implicitHeight: stack.height + 10 + 18
        color: "transparent"
        visible: root.open && Recorder.active

        Panel {
            id: stack
            property real dy: 8
            x: 18
            y: (root.atTop ? 10 : 18) + dy
            width: 300
            height: songRow.height + 12
            opacity: 0

            Connections {
                target: pop
                function onVisibleChanged() {
                    if (pop.visible) {
                        stack.opacity = 0;
                        stack.dy = 8;
                        rise.restart();
                    }
                }
            }

            ParallelAnimation {
                id: rise
                NumberAnimation {
                    target: stack
                    property: "opacity"
                    to: 1
                    duration: 220
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.curves.ease
                }
                NumberAnimation {
                    target: stack
                    property: "dy"
                    to: 0
                    duration: 220
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.curves.ease
                }
            }

            HoverHandler {
                id: stackHover
                onHoveredChanged: if (!hovered) closer.restart()
            }

            Rectangle {
                id: songRow
                x: 6
                y: 6
                width: 288
                height: 34
                radius: 6
                color: rowHover.hovered ? Theme.c.p3 : "transparent"

                Row {
                    x: 10
                    height: parent.height
                    spacing: 10

                    ClippingRectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 18
                        height: 18
                        radius: 9
                        color: Theme.c.p3

                        Image {
                            anchors.fill: parent
                            source: Players.active?.trackArtUrl ?? ""
                            sourceSize: Qt.size(36, 36)
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            cache: false
                        }
                    }

                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 240
                        elide: Text.ElideRight
                        size: 14
                        text: (root.artist ? root.artist + " – " : "") + root.song
                    }
                }

                HoverHandler {
                    id: rowHover
                    cursorShape: Qt.PointingHandCursor
                }

                TapHandler {
                    onTapped: {
                        root.open = false;
                        ShellState.toggle("player");
                    }
                }
            }
        }
    }
}
