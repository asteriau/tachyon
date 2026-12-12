import QtQuick
import QtQuick.Effects
import qs.common
import qs.widgets
import "pages.js" as P

Item {
    id: root

    required property var row
    property string term: ""
    property bool open: false
    readonly property string url: Config.options[row.k]

    width: parent?.width ?? 0
    height: 44

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: Look.c.el2
        opacity: hover.hovered || root.open ? 1 : 0
        Behavior on opacity {
            NumberAnimation {
                duration: 200
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curves.ease
            }
        }
    }

    Label {
        x: 12
        anchors.verticalCenter: parent.verticalCenter
        size: 14
        text: root.row.label

        Mark {
            term: root.term
        }
        color: Look.c.fg
    }

    Row {
        anchors.right: parent.right
        anchors.rightMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8

        Label {
            anchors.verticalCenter: parent.verticalCenter
            size: 14
            text: P.engineName(root.url)
            color: Look.c.fg2
        }

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: "unfold_more"
            size: 18
            color: Look.c.fg3
        }
    }

    HoverHandler {
        id: hover
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        onTapped: root.open ? root.open = false : menu.show()
    }

    Item {
        id: menu

        function show(): void {
            const w = root.Window.window;
            if (!w)
                return;
            parent = w.contentItem;
            const p = root.mapToItem(parent, root.width - 8 - box.width, root.height + 2);
            box.x = p.x;
            box.y = Math.min(p.y, parent.height - box.height - 8);
            root.open = true;
            box.forceActiveFocus();
        }

        anchors.fill: parent
        visible: root.open || box.opacity > 0
        z: 100

        MouseArea {
            anchors.fill: parent
            enabled: root.open
            onPressed: root.open = false
        }

        RectangularShadow {
            anchors.fill: box
            radius: box.radius
            blur: 28
            offset.y: 10
            color: Theme.light ? Qt.rgba(40 / 255, 32 / 255, 28 / 255, .25) : Qt.rgba(10 / 255, 10 / 255, 10 / 255, .55)
            opacity: box.opacity
            scale: box.scale
            transformOrigin: Item.TopRight
        }

        Rectangle {
            id: box
            width: Math.max(180, list.implicitWidth + 8)
            height: list.height + 8
            radius: 10
            color: Look.c.p3
            opacity: root.open ? 1 : 0
            scale: root.open ? 1 : 0.96
            transformOrigin: Item.TopRight
            Keys.onEscapePressed: root.open = false

            Behavior on opacity {
                NumberAnimation {
                    duration: 150
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.curves.effects
                }
            }
            Behavior on scale {
                NumberAnimation {
                    duration: 280
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.curves.dec
                }
            }

            Column {
                id: list
                x: 4
                y: 4
                width: parent.width - 8

                Repeater {
                    model: P.engines

                    Item {
                        id: eng
                        required property var modelData
                        readonly property bool chosen: root.url === modelData[1]
                        width: parent.width
                        implicitWidth: name.implicitWidth + 12 + 6 + 24 + 12
                        height: 36

                        Rectangle {
                            anchors.fill: parent
                            radius: 7
                            color: Look.c.p4
                            opacity: engHover.hovered ? 1 : 0
                        }

                        Label {
                            id: name
                            x: 12
                            anchors.verticalCenter: parent.verticalCenter
                            size: 14
                            text: eng.modelData[0]
                            color: eng.chosen || engHover.hovered ? Look.c.fg : Look.c.fg2
                        }

                        Rectangle {
                            x: parent.width - 6 - 12 - 3.5
                            anchors.verticalCenter: parent.verticalCenter
                            width: 7
                            height: 7
                            radius: 3.5
                            color: Look.c.accent
                            visible: eng.chosen
                        }

                        HoverHandler {
                            id: engHover
                            cursorShape: Qt.PointingHandCursor
                        }

                        TapHandler {
                            onTapped: {
                                Config.set(root.row.k, eng.modelData[1]);
                                root.open = false;
                            }
                        }
                    }
                }
            }
        }
    }
}
