import QtQuick
import qs.common
import qs.widgets

Item {
    id: root

    property string what

    signal turnOn

    width: parent?.width ?? 380
    height: 52

    Label {
        x: 14
        height: 52
        size: 14
        style: Text.Normal
        color: Theme.c.fg2
        text: root.what + " is off"
    }

    TextButton {
        anchors.right: parent.right
        anchors.rightMargin: 2
        y: 8
        text: "Turn on"
        onPicked: root.turnOn()
    }
}
