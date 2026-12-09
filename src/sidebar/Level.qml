import QtQuick
import Quickshell.Widgets
import qs.common
import qs.widgets

Item {
    id: root

    property string glyph
    property string image
    property string name
    property real value
    property bool muted
    property bool canMute: true
    property string valueText: Math.round(value * 100)
    property real valueWidth: 36

    signal moved(real v)
    signal mute

    width: parent?.width ?? 380
    height: 44

    component Fx: ColorAnimation {
        duration: 250
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.curves.effects
    }

    readonly property color ink: muted ? Theme.c.fg3 : Theme.c.accent

    Item {
        x: root.canMute ? 6 : 14
        width: root.canMute ? 36 : 20
        height: 44

        Rectangle {
            visible: root.canMute
            anchors.centerIn: parent
            width: 36
            height: 36
            radius: 8
            color: Theme.c.p3
            opacity: muteHover.hovered ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 150 } }
        }

        Icon {
            visible: root.image === ""
            anchors.centerIn: parent
            name: root.glyph
            size: 20
            style: Text.Normal
            color: Theme.c.fg2
            opacity: root.muted && root.name ? .45 : 1
        }

        IconImage {
            visible: root.image !== ""
            anchors.centerIn: parent
            implicitSize: 20
            source: root.image
            opacity: root.muted ? .45 : 1
        }

        HoverHandler {
            id: muteHover
            enabled: root.canMute
            cursorShape: Qt.PointingHandCursor
        }

        TapHandler {
            enabled: root.canMute
            onTapped: root.mute()
        }
    }

    Label {
        visible: root.name !== ""
        x: 46
        width: 76
        height: 44
        size: 14
        style: Text.Normal
        elide: Text.ElideRight
        text: root.name
        color: root.muted ? Theme.c.fg3 : Theme.c.fg2
        Behavior on color { Fx {} }
    }

    Item {
        id: range

        readonly property real v: Math.max(0, Math.min(1, root.value))

        x: root.name ? 46 + 76 + 12 : 46
        width: root.width - x - 8 - root.valueWidth - 12
        y: 10
        height: 24

        Rectangle {
            y: 10
            width: Math.max(0, (range.width - 4) * range.v - 4)
            height: 4
            radius: 2
            color: root.ink
            Behavior on color { Fx {} }
        }

        Rectangle {
            x: (range.width - 4) * range.v
            y: 4
            width: 4
            height: 16
            radius: 2
            color: root.ink
            Behavior on color { Fx {} }
        }

        Rectangle {
            x: range.width - width
            y: 10
            width: Math.max(0, (range.width - 4) * (1 - range.v) - 4)
            height: 4
            radius: 2
            color: Theme.alpha(root.ink, root.muted ? .22 : .2)
            Behavior on color { Fx {} }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            preventStealing: true
            function at(x: real): real {
                return Math.max(0, Math.min(1, (x - 2) / (range.width - 4)));
            }
            onPressed: e => root.moved(at(e.x))
            onPositionChanged: e => {
                if (pressed)
                    root.moved(at(e.x));
            }
            onWheel: e => root.moved(Math.max(0, Math.min(1, range.v + (e.angleDelta.y > 0 ? .05 : -.05))))
        }
    }

    Label {
        x: root.width - 8 - root.valueWidth
        width: root.valueWidth
        height: 44
        size: 14
        style: Text.Normal
        horizontalAlignment: root.valueWidth > 36 ? Text.AlignRight : Text.AlignHCenter
        rightPadding: root.valueWidth > 36 ? 4 : 0
        text: root.valueText
        color: root.muted ? Theme.c.fg3 : Theme.c.fg2
        Behavior on color { Fx {} }
    }
}
