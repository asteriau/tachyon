import QtQuick
import qs.common
import qs.widgets
import "pages.js" as P

Item {
    id: root

    required property var row
    property string term: ""
    readonly property var o: Config.options
    readonly property bool on: !!o[row.k]
    readonly property bool off: !P.depOn(row.dep, o)

    width: parent?.width ?? 0
    height: Math.max(44, words.implicitHeight + 11)
    opacity: off ? 0.35 : 1
    enabled: !off

    Behavior on opacity {
        NumberAnimation {
            duration: 250
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curves.ease
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: Look.c.el2
        opacity: hover.hovered ? 1 : 0
        Behavior on opacity {
            NumberAnimation {
                duration: 200
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curves.ease
            }
        }
    }

    Column {
        id: words
        x: root.row.dep && !root.term ? 44 : 12
        width: parent.width - x - 52
        anchors.verticalCenter: parent.verticalCenter
        spacing: 1

        Label {
            width: parent.width
            size: 14
            wrapMode: Text.Wrap
            text: root.row.label

            Mark {
                term: root.term
            }
            color: root.on ? Look.c.fg : Look.c.fg2
            Behavior on color {
                ColorAnimation {
                    duration: 280
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.curves.effects
                }
            }
        }

        Label {
            width: parent.width
            visible: text !== ""
            size: 12
            wrapMode: Text.Wrap
            text: root.row.desc ?? ""

            Mark {
                term: root.term
                on: root.row.label.toLowerCase().indexOf(root.term.trim().toLowerCase()) < 0
            }
            color: Look.c.fg3
        }
    }

    Rectangle {
        x: parent.width - 8 - 18 - 3.5
        anchors.verticalCenter: parent.verticalCenter
        width: 7
        height: 7
        radius: 3.5
        color: root.on ? Look.c.accent : "transparent"
        border.width: root.on ? 0 : 1.5
        border.color: Look.c.fg3
        Behavior on color {
            ColorAnimation {
                duration: 280
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curves.effects
            }
        }
    }

    HoverHandler {
        id: hover
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        onTapped: Config.set(root.row.k, !root.on)
    }
}
