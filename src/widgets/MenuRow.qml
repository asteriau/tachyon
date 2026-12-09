import QtQuick
import Quickshell.Widgets
import qs.common

Item {
    id: root

    property string label
    property string glyph
    property string image
    property bool checked
    property bool more
    property bool bad

    signal picked

    implicitWidth: text.implicitWidth + 22 + (glyph || image ? 30 : 0) + (more ? 30 : 0)
    implicitHeight: 36
    opacity: enabled ? 1 : .4

    Rectangle {
        anchors.fill: parent
        radius: 7
        color: Theme.light ? Theme.c.p2 : Theme.c.p4
        opacity: hover.hovered ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 120 } }
    }

    Icon {
        visible: root.glyph !== "" || root.checked && !root.image
        x: 10
        height: 36
        name: root.checked && !root.glyph ? "check" : root.glyph
        size: 18
        style: Text.Normal
        color: text.color
    }

    IconImage {
        visible: root.image !== ""
        x: 10
        y: 9
        implicitSize: 18
        source: root.image
    }

    Label {
        id: text
        x: root.glyph || root.image || root.checked ? 40 : 12
        height: 36
        text: root.label
        size: 14
        style: Text.Normal
        color: hover.hovered ? (root.bad ? "#e6a6a0" : Theme.c.fg) : Theme.c.fg2
    }

    Icon {
        visible: root.more
        x: root.width - 28
        height: 36
        name: "chevron_right"
        size: 18
        style: Text.Normal
        color: text.color
    }

    HoverHandler {
        id: hover
        enabled: root.enabled
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        enabled: root.enabled
        onTapped: root.picked()
    }
}
