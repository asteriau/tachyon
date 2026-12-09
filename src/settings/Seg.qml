import QtQuick
import QtQuick.Effects
import qs.common
import qs.widgets

Rectangle {
    id: root

    required property var opts
    property string value
    signal pick(string v)

    width: row.implicitWidth + 6
    height: 36
    radius: 11
    color: Look.c.ctl

    Item {
        id: mk
        readonly property Item target: rep.count ? rep.itemAt(Math.max(0, root.opts.findIndex(o => o[0] === root.value))) : null
        property bool ready: false
        x: 3 + (target?.x ?? 0)
        y: 3
        width: target?.width ?? 0
        height: 30
        Component.onCompleted: Qt.callLater(() => ready = true)

        Behavior on x {
            enabled: mk.ready
            NumberAnimation {
                duration: 450
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Look.spatial
            }
        }
        Behavior on width {
            enabled: mk.ready
            NumberAnimation {
                duration: 450
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Look.spatial
            }
        }

        RectangularShadow {
            anchors.fill: parent
            offset.y: 1
            blur: 3
            radius: 8
            color: Qt.rgba(0, 0, 0, Theme.light ? 0.1 : 0.35)
        }

        Rectangle {
            anchors.fill: parent
            anchors.margins: -1
            radius: 9
            color: Theme.light ? Qt.rgba(21 / 255, 21 / 255, 21 / 255, 0.1) : Qt.rgba(74 / 255, 70 / 255, 68 / 255, 0.5)
        }

        Rectangle {
            anchors.fill: parent
            radius: 8
            color: Look.c.sel
        }
    }

    Row {
        id: row
        x: 3
        y: 3

        Repeater {
            id: rep
            model: root.opts

            Item {
                id: opt
                required property var modelData
                readonly property bool on: root.value === modelData[0]
                width: inner.implicitWidth + 26
                height: 30

                Row {
                    id: inner
                    anchors.centerIn: parent
                    spacing: 7

                    Icon {
                        visible: opt.modelData.length > 2
                        anchors.verticalCenter: parent.verticalCenter
                        name: opt.modelData[2] ?? ""
                        size: 18
                        color: lbl.color
                    }

                    Label {
                        id: lbl
                        anchors.verticalCenter: parent.verticalCenter
                        size: 14
                        text: opt.modelData[1]
                        color: opt.on || hover.hovered ? Look.c.fg : Look.c.fg2
                        Behavior on color {
                            ColorAnimation {
                                duration: 200
                            }
                        }
                    }
                }

                HoverHandler {
                    id: hover
                    cursorShape: Qt.PointingHandCursor
                }

                TapHandler {
                    onTapped: root.pick(opt.modelData[0])
                }
            }
        }
    }
}
