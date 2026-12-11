import QtQuick
import QtQuick.Effects
import Quickshell.Services.Mpris
import Quickshell.Widgets
import qs.common
import qs.core
import qs.services
import qs.widgets

Item {
    id: root

    readonly property MprisPlayer player: Players.active
    readonly property string title: player?.trackTitle ?? ""
    readonly property string artUrl: player?.trackArtUrl ?? ""
    property string shownTitle: title
    property string shownArt: artUrl
    property real face: 1
    readonly property bool paused: !(player?.isPlaying ?? false)
    readonly property Item pill: shade
    readonly property real titleWidth: Math.min(329, label.implicitWidth)
    readonly property real titleX: Math.round((width - titleWidth) / 2)

    visible: opacity > 0
    opacity: title !== "" && !Recorder.active ? 1 : 0
    Behavior on opacity {
        NumberAnimation {
            duration: 220
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curves.ease
        }
    }

    onTitleChanged: {
        if (title === "")
            return;
        if (shownTitle === "") {
            shownTitle = title;
            shownArt = artUrl;
            return;
        }
        swap.restart();
    }
    onArtUrlChanged: if (!swap.running && title === shownTitle) shownArt = artUrl

    SequentialAnimation {
        id: swap
        NumberAnimation {
            target: root
            property: "face"
            to: 0
            duration: 110
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curves.exit
        }
        ScriptAction {
            script: {
                root.shownTitle = root.title;
                root.shownArt = root.artUrl;
            }
        }
        NumberAnimation {
            target: root
            property: "face"
            to: 1
            duration: 220
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curves.effects
        }
    }
    width: parent.width
    height: 38

    component Ease: NumberAnimation {
        duration: 350
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.curves.ease
    }

    Shade {
        id: shade
        x: root.titleX - 35
        y: 3
        width: root.titleWidth + 47
        height: 32
        lit: hover.hovered || ShellState.player
    }

    RectangularShadow {
        x: disc.x
        y: disc.y
        width: 26
        height: 26
        radius: 13
        offset.y: 4
        blur: 6
        color: Qt.rgba(0, 0, 0, .6)
        opacity: disc.opacity * root.face
    }

    RectangularShadow {
        x: disc.x
        y: disc.y
        width: 26
        height: 26
        radius: 13
        offset.y: 2
        blur: 2
        color: Qt.rgba(0, 0, 0, .8)
        opacity: disc.opacity * root.face
    }

    ClippingRectangle {
        id: disc
        x: root.titleX - 32
        y: 6
        width: 26
        height: 26
        radius: 13
        color: Theme.c.p3

        Image {
            id: art
            anchors.fill: parent
            source: root.shownArt
            sourceSize: Qt.size(52, 52)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: false
        }

        ShaderEffect {
            anchors.fill: parent
            opacity: root.paused ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { Ease {} }
            property var source: art
            fragmentShader: Qt.resolvedUrl("../shaders/grey.frag.qsb")
        }

        opacity: (root.paused ? .45 : 1) * root.face
        Behavior on opacity { enabled: !swap.running; Ease {} }

        Rectangle {
            anchors.fill: parent
            radius: 13
            color: "transparent"
            border.width: 1
            border.color: Qt.rgba(232 / 255, 227 / 255, 227 / 255, .08)
        }
    }

    Item {
        id: titleBox
        readonly property bool long: label.implicitWidth > 330
        x: root.titleX - 14
        width: root.titleWidth + 14
        height: 38
        clip: true
        layer.enabled: long
        layer.effect: ShaderEffect {
            property real from: 1 - 36 / titleBox.width
            fragmentShader: Qt.resolvedUrl("../shaders/fade.frag.qsb")
        }

        Ink {
            target: label
        }

        Label {
            id: label
            x: 14
            width: root.titleWidth
            height: 38
            text: root.shownTitle
            weight: 450
            opacity: root.face
            color: root.paused ? Theme.c.fg2 : Theme.c.fg
            Behavior on color { ColorAnimation { duration: 350; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.ease } }
        }
    }

    Item {
        x: shade.x
        width: shade.width
        height: 38

        HoverHandler {
            id: hover
            cursorShape: Qt.PointingHandCursor
        }

        TapHandler {
            acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
            onTapped: (p, button) => {
                if (button === Qt.RightButton)
                    root.player?.next();
                else if (button === Qt.MiddleButton)
                    root.player?.togglePlaying();
                else
                    ShellState.toggle("player");
            }
        }
    }
}
