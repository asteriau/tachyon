import QtQuick
import qs.common

Rectangle {
    id: root

    property string text
    property string glyph

    signal picked

    implicitWidth: glyph ? 30 : label.implicitWidth + 24
    implicitHeight: 30
    radius: 6
    color: hover.hovered ? Theme.c.p4 : Theme.c.p3
    Behavior on color { ColorAnimation { duration: 150 } }

    Label {
        id: label
        visible: !root.glyph
        anchors.centerIn: parent
        style: Text.Normal
        size: 12
        text: root.text
    }

    Icon {
        visible: root.glyph !== ""
        anchors.centerIn: parent
        name: root.glyph
        size: 17
        style: Text.Normal
        color: hover.hovered ? Theme.c.fg : Theme.c.fg2
    }

    HoverHandler {
        id: hover
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        onTapped: root.picked()
    }
}
