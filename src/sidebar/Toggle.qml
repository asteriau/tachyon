import QtQuick
import qs.common
import qs.widgets

Item {
    id: root

    required property string name
    required property string onIcon
    required property string offIcon
    required property bool on
    required property string status
    property bool lit

    signal flip
    signal menu

    implicitWidth: 60
    implicitHeight: 70

    readonly property bool hovered: hover.hovered

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: Theme.c.p2
        opacity: hover.hovered || root.lit ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 150 } }
    }

    Item {
        id: face
        anchors.fill: parent

        Icon {
            x: 18
            y: 15
            width: 24
            height: 24
            size: 24
            fill: root.on ? 1 : 0
            style: Text.Normal
            name: root.on ? root.onIcon : root.offIcon
            color: root.on ? Theme.c.fg : Theme.c.fg2
            Behavior on color { ColorAnimation { duration: 200 } }
            Behavior on fill { NumberAnimation { duration: 200 } }
        }

        Rectangle {
            x: 27
            y: 49
            width: 7
            height: 7
            radius: 3.5
            color: root.on ? Theme.c.accent : Theme.c.dotEmpty
            Behavior on color { ColorAnimation { duration: 200 } }
        }

        SequentialAnimation {
            id: ping
            NumberAnimation { target: face; property: "scale"; to: .94; duration: 140; easing.type: Easing.OutCubic }
            NumberAnimation { target: face; property: "scale"; to: 1; duration: 210; easing.type: Easing.OutCubic }
        }
    }

    HoverHandler {
        id: hover
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onTapped: (p, button) => {
            ping.restart();
            if (button === Qt.RightButton)
                root.menu();
            else
                root.flip();
        }
    }
}
