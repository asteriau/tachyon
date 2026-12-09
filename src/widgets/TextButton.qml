import QtQuick
import qs.common

Item {
    id: root

    property string text
    property real pad: 12

    signal picked

    implicitWidth: label.implicitWidth + 2 * pad
    implicitHeight: 36

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: Theme.c.p3
        opacity: hover.hovered ? 1 : 0
    }

    Label {
        id: label
        anchors.centerIn: parent
        size: 14
        style: Text.Normal
        color: hover.hovered ? Theme.c.fg : Theme.c.fg2
        text: root.text
    }

    HoverHandler {
        id: hover
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        onTapped: root.picked()
    }
}
