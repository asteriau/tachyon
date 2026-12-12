import QtQuick
import qs.common
import qs.widgets

Item {
    id: root

    required property var row
    property string term: ""

    width: parent?.width ?? 0
    height: Math.max(44, words.implicitHeight + 11)

    Column {
        id: words
        x: 12
        width: parent.width - x - opts.width - 16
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
            color: Look.c.fg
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

    Row {
        id: opts
        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2

        Repeater {
            model: root.row.opts

            Item {
                id: opt
                required property var modelData
                readonly property bool chosen: Config.options[root.row.k] === modelData[0]
                width: inner.width + 20
                height: 30

                Rectangle {
                    anchors.fill: parent
                    radius: 7
                    color: Look.c.el2
                    opacity: hover.hovered && !opt.chosen ? 1 : 0
                    Behavior on opacity {
                        NumberAnimation {
                            duration: 200
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: Theme.curves.ease
                        }
                    }
                }

                Row {
                    id: inner
                    x: 10
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 7
                        height: 7
                        radius: 3.5
                        color: Look.c.accent
                        scale: opt.chosen ? 1 : 0
                        opacity: opt.chosen ? 1 : 0
                        Behavior on scale {
                            NumberAnimation {
                                duration: 280
                                easing.type: Easing.BezierSpline
                                easing.bezierCurve: Theme.curves.effects
                            }
                        }
                        Behavior on opacity {
                            NumberAnimation {
                                duration: 280
                                easing.type: Easing.BezierSpline
                                easing.bezierCurve: Theme.curves.effects
                            }
                        }
                    }

                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        size: 14
                        text: opt.modelData[1]
                        color: opt.chosen ? Look.c.fg : hover.hovered ? Look.c.fg2 : Look.c.fg3
                        Behavior on color {
                            ColorAnimation {
                                duration: 200
                                easing.type: Easing.BezierSpline
                                easing.bezierCurve: Theme.curves.ease
                            }
                        }
                    }
                }

                HoverHandler {
                    id: hover
                    cursorShape: Qt.PointingHandCursor
                }

                TapHandler {
                    onTapped: Config.set(root.row.k, opt.modelData[0])
                }
            }
        }
    }
}
