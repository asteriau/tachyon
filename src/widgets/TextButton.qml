import QtQuick
import qs.common

Item {
    id: root

    property string text

    signal picked

    implicitWidth: label.implicitWidth + 24
    implicitHeight: 36

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: Theme.c.p3
        opacity: hover.hovered ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 150 } }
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
