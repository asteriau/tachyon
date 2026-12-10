import QtQuick
import QtQuick.Shapes
import Quickshell
import qs.common
import qs.services
import qs.widgets

Item {
    id: root

    required property var lock
    property bool on: false
    readonly property var dec: Theme.curves.dec
    property bool waking: false
    property bool booting: false
    property date now: new Date()

    focus: true
    Keys.onPressed: e => {
        root.lock.key(e);
        e.accepted = true;
    }

    Component.onCompleted: {
        forceActiveFocus();
        Qt.callLater(() => root.on = Qt.binding(() => root.lock.shown));
        if (lock.boot) {
            booting = true;
            black.opacity = 1;
            bootAnim.start();
        }
    }

    Connections {
        target: root.lock
        function onRestingChanged() {
            if (!root.lock.resting) {
                root.waking = true;
                wake.restart();
            }
        }
        function onShakesChanged() {
            shake.restart();
        }
    }

    Timer {
        id: wake
        interval: 300
        onTriggered: root.waking = false
    }

    Timer {
        interval: 1000 * (60 - root.now.getSeconds()) + 50
        running: true
        repeat: false
        onTriggered: {
            root.now = new Date();
            restart();
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onPositionChanged: root.lock.poke()
        onPressed: root.lock.poke()
        onWheel: root.lock.poke()
    }

    Item {
        anchors.fill: parent
        scale: root.on ? 1.03 : 1

        Behavior on scale {
            NumberAnimation {
                duration: 450
                easing.type: Easing.BezierSpline
                easing.bezierCurve: root.dec
            }
        }

        Rectangle {
            anchors.fill: parent
            color: Theme.c.bg
            visible: !Config.options.wallpaper
        }

        Image {
            id: pic
            anchors.fill: parent
            source: Config.options.wallpaper ? "file://" + Config.options.wallpaper.replace(/^~/, Quickshell.env("HOME")) : ""
            sourceSize: Qt.size(root.width, root.height)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: false
        }

        Blur {
            anchors.fill: parent
            source: pic
            radius: 9
            scaleDown: 2
            hideSource: false
            visible: Config.options.wallpaper !== ""
            opacity: root.on ? 1 : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: 450
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: root.dec
                }
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.light ? Qt.rgba(232 / 255, 227 / 255, 227 / 255, 0.22) : Qt.rgba(10 / 255, 10 / 255, 10 / 255, 0.22)
        opacity: root.on ? 1 : 0
        Behavior on opacity {
            NumberAnimation {
                duration: 450
                easing.type: Easing.InOutQuad
            }
        }
    }

    Item {
        anchors.fill: parent
        clip: true
        opacity: root.on ? 1 : 0
        Behavior on opacity {
            NumberAnimation {
                duration: 450
                easing.type: Easing.InOutQuad
            }
        }

        Shape {
            readonly property real rx: root.width * 1.2
            readonly property real ry: root.height * 0.7
            x: root.width / 2 - rx
            y: -ry
            width: rx * 2
            height: rx * 2
            preferredRendererType: Shape.CurveRenderer
            transform: Scale {
                origin.x: 0
                origin.y: 0
                yScale: shadeShape.ry / shadeShape.rx
            }

            ShapePath {
                strokeWidth: -1
                fillGradient: RadialGradient {
                    centerX: shadeShape.rx
                    centerY: shadeShape.rx
                    centerRadius: shadeShape.rx
                    focalX: centerX
                    focalY: centerY
                    GradientStop {
                        position: 0
                        color: Qt.rgba(0, 0, 0, Theme.light ? 0.32 : 0.55)
                    }
                    GradientStop {
                        position: 0.45
                        color: Qt.rgba(0, 0, 0, Theme.light ? 0.1 : 0.2)
                    }
                    GradientStop {
                        position: 0.75
                        color: "transparent"
                    }
                }
                PathRectangle {
                    x: 0
                    y: 0
                    width: shadeShape.rx * 2
                    height: shadeShape.rx * 2
                }
            }
            id: shadeShape
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.35)
        opacity: root.lock.resting ? 1 : 0
        Behavior on opacity {
            NumberAnimation {
                duration: root.waking ? 250 : 1600
                easing.type: Easing.InOutQuad
            }
        }
    }

    Item {
        anchors.fill: parent
        opacity: root.on ? 1 : 0

        Behavior on opacity {
            SequentialAnimation {
                PauseAnimation {
                    duration: root.on ? 250 : 0
                }
                NumberAnimation {
                    duration: 220
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: root.dec
                }
            }
        }

        Column {
            id: grp
            property real lift: 0
            anchors.horizontalCenter: parent.horizontalCenter
            y: Math.round(root.height * 0.07) + lift

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatTime(root.now, "hh:mm")
                color: Theme.c.fg
                font.family: Theme.fontUi
                font.pixelSize: 184
                font.letterSpacing: -4.6
                font.variableAxes: ({ "wght": 410, "opsz": 144 })
                renderType: Text.CurveRendering
                height: 184
                verticalAlignment: Text.AlignVCenter
                opacity: root.lock.resting ? 0.55 : 1
                Behavior on opacity {
                    NumberAnimation {
                        duration: root.waking ? 250 : 1600
                        easing.type: Easing.InOutQuad
                    }
                }
            }

            Item {
                width: 1
                height: 8
            }

            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatDate(root.now, "dddd d MMMM")
                size: 22
                weight: 560
                height: 26
                opacity: root.lock.resting ? 0.4 : 0.85
                Behavior on opacity {
                    NumberAnimation {
                        duration: root.waking ? 250 : 1600
                        easing.type: Easing.InOutQuad
                    }
                }
            }
        }

        Slab {
            id: row
            property real st: 0
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.horizontalCenterOffset: 11 * Math.exp(-st / 0.13) * Math.sin(2 * Math.PI * 8.5 * st)
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 20
            width: pieces.implicitWidth
            height: 38
            radius: 10
            opacity: root.lock.resting ? 0 : 1

            Behavior on opacity {
                NumberAnimation {
                    duration: root.waking ? 250 : 1600
                    easing.type: Easing.InOutQuad
                }
            }

            NumberAnimation {
                id: shake
                target: row
                property: "st"
                from: 0
                to: 0.56
                duration: 560
                onFinished: row.st = 0
            }

            Row {
                id: pieces
                height: 38

                Row {
                    height: 38
                    leftPadding: 12
                    rightPadding: 14
                    spacing: 8

                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: String.fromCodePoint(0xe853)
                        size: 18
                        fill: 1
                        color: Theme.c.fg2
                    }

                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        text: Quickshell.env("USER") || ""
                    }
                }

                Rectangle {
                    width: 1
                    height: 38
                    color: Theme.alpha(Theme.c.fg, 0.1)
                }

                Item {
                    width: 250
                    height: 38

                    Label {
                        anchors.centerIn: parent
                        size: 14
                        weight: 450
                        text: root.lock.bad ? "Wrong password" : "Enter password"
                        color: root.lock.bad ? Theme.c.red : Theme.c.fg3
                        opacity: root.lock.text.length ? 0 : 1
                        Behavior on opacity {
                            NumberAnimation {
                                duration: 120
                            }
                        }
                    }

                    Row {
                        anchors.centerIn: parent
                        height: 38
                        visible: root.lock.text.length > 0

                        Repeater {
                            model: root.lock.text.length

                            Item {
                                id: dot
                                required property int index
                                width: 13
                                height: 38

                                Rectangle {
                                    anchors.centerIn: parent
                                    width: 7
                                    height: 7
                                    radius: 3.5
                                    color: root.lock.busy ? Theme.c.accent : Theme.c.fg
                                    Behavior on color {
                                        ColorAnimation {
                                            duration: 200
                                        }
                                    }
                                    ParallelAnimation {
                                        running: dot.index + 1 === root.lock.added
                                        NumberAnimation {
                                            target: dot
                                            property: "opacity"
                                            from: 0
                                            to: 1
                                            duration: 220
                                            easing.type: Easing.BezierSpline
                                            easing.bezierCurve: Theme.curves.spatial
                                        }
                                        NumberAnimation {
                                            target: dot
                                            property: "scale"
                                            from: 0.4
                                            to: 1
                                            duration: 220
                                            easing.type: Easing.BezierSpline
                                            easing.bezierCurve: Theme.curves.spatial
                                        }
                                    }
                                }
                            }
                        }

                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 1.5
                            height: 18
                            radius: 1
                            color: Theme.c.accent
                            opacity: blink.on ? 1 : 0
                        }

                        Timer {
                            id: blink
                            property bool on: true
                            interval: 550
                            repeat: true
                            running: root.on && root.lock.text.length > 0 && !root.lock.resting
                            onRunningChanged: on = true
                            onTriggered: on = !on
                        }

                        Connections {
                            target: root.lock
                            function onTextChanged() {
                                blink.on = true;
                                blink.restart();
                            }
                        }
                    }

                    TapHandler {
                        onTapped: root.lock.submit()
                    }
                }

                Rectangle {
                    visible: Battery.present
                    width: 1
                    height: 38
                    color: Theme.alpha(Theme.c.fg, 0.1)
                }

                Row {
                    visible: Battery.present
                    height: 38
                    leftPadding: 14
                    rightPadding: 14
                    spacing: 8

                    Item {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 21 + 2 + 3
                        height: 11

                        Rectangle {
                            width: 21
                            height: 11
                            radius: 3.5
                            color: "transparent"
                            border.width: 1.5
                            border.color: Theme.c.fg2

                            Rectangle {
                                x: 2.5
                                y: 2.5
                                height: 6
                                radius: 1.5
                                width: 16 * Battery.level / 100
                                color: Battery.charging ? Theme.c.green : Battery.level <= 15 ? Theme.c.red : Theme.c.fg
                            }
                        }

                        Rectangle {
                            x: 22
                            y: 3.5
                            width: 2
                            height: 4
                            radius: 1
                            color: Theme.c.fg2
                        }
                    }

                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        text: Battery.level + "%"
                        color: !Battery.charging && Battery.level <= 15 ? Theme.c.red : Theme.c.fg
                    }
                }
            }
        }

        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 70
            height: 14
            size: 13
            weight: 500
            color: Theme.c.fg
            text: "Caps Lock is on"
            opacity: root.lock.caps ? 0.84 : 0
            Behavior on opacity {
                NumberAnimation {
                    duration: root.lock.caps ? 240 : 180
                    easing.type: root.lock.caps ? Easing.OutQuad : Easing.InQuad
                }
            }
        }
    }

    Rectangle {
        id: black
        anchors.fill: parent
        color: "black"
        opacity: 0
    }

    SequentialAnimation {
        id: bootAnim
        PauseAnimation {
            duration: 385
        }
        NumberAnimation {
            target: black
            property: "opacity"
            to: 0
            duration: 715
            easing.type: Easing.OutQuad
        }
    }

    SequentialAnimation {
        running: root.booting
        ScriptAction {
            script: {
                grp.opacity = 0;
                grp.lift = 8;
            }
        }
        PauseAnimation {
            duration: 520
        }
        ParallelAnimation {
            NumberAnimation {
                target: grp
                property: "opacity"
                to: 1
                duration: 780
                easing.type: Easing.BezierSpline
                easing.bezierCurve: root.dec
            }
            NumberAnimation {
                target: grp
                property: "lift"
                to: 0
                duration: 780
                easing.type: Easing.BezierSpline
                easing.bezierCurve: root.dec
            }
        }
    }
}
