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
    readonly property bool paused: !(player?.isPlaying ?? false)
    readonly property Item pill: shade
    readonly property real titleWidth: Math.min(380, label.implicitWidth)

    visible: title !== ""
    width: parent.width
    height: 38

    component Ease: NumberAnimation {
        duration: 350
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.curves.ease
    }

    Shade {
        id: shade
        x: label.x - 39
        y: 3
        width: root.titleWidth + 51
        height: 32
        lit: hover.hovered || ShellState.player
    }

    RectangularShadow {
        x: disc.x
        y: disc.y
        width: 26
        height: 26
        radius: 13
        offset.y: 2
        blur: 6
        color: Qt.rgba(0, 0, 0, Theme.light ? .2 : .7)
        opacity: disc.opacity
    }

    ClippingRectangle {
        id: disc
        x: label.x - 36
        y: 6
        width: 26
        height: 26
        radius: 13
        color: Theme.c.p3

        Image {
            id: art
            anchors.fill: parent
            source: root.player?.trackArtUrl ?? ""
            sourceSize: Qt.size(52, 52)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: false
            visible: !root.paused
        }

        ShaderEffect {
            anchors.fill: parent
            visible: root.paused
            property var source: art
            fragmentShader: Qt.resolvedUrl("../shaders/grey.frag.qsb")
        }

        opacity: root.paused ? .45 : 1
        Behavior on opacity { Ease {} }
    }

    Label {
        id: label
        x: Math.round((root.width - root.titleWidth) / 2)
        width: root.titleWidth
        height: 38
        text: root.title
        clip: true
        color: root.paused ? Theme.c.fg2 : Theme.c.fg
        Behavior on color { ColorAnimation { duration: 350; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.ease } }
    }

    FadeEnd {
        x: label.x + label.width - width
        height: 38
        base: hover.hovered || ShellState.player ? Theme.c.p3 : Theme.c.bg
        visible: label.implicitWidth > 381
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
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onTapped: (p, button) => {
                if (button === Qt.RightButton)
                    root.player?.next();
                else
                    ShellState.toggle("player");
            }
        }
    }
}
