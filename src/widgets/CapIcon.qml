import QtQuick
import qs.common

Item {
    id: root

    property string name
    property color color: Theme.c.fg
    readonly property var points: ({ wifi: 0xe63e, wifi_off: 0xe648, lan: 0xeb2f, bluetooth: 0xe1a7, volume_up: 0xe050, volume_off: 0xe04f })

    FontMetrics {
        id: ui
        font.family: Theme.fontUi
        font.pixelSize: 15
    }

    TextMetrics {
        id: cap
        font: ui.font
        text: "H"
    }

    TextMetrics {
        id: ink
        font.family: Theme.fontIcon
        font.pixelSize: 100
        text: String.fromCodePoint(root.points[root.name] ?? 0xe5cd)
    }

    readonly property real capH: cap.tightBoundingRect.height
    readonly property real size: ink.tightBoundingRect.height > 0 ? capH / ink.tightBoundingRect.height * 100 : 16
    readonly property real capMid: (38 - ui.height) / 2 + ui.ascent - capH / 2

    FontMetrics {
        id: ic
        font.family: Theme.fontIcon
        font.pixelSize: root.size
    }

    readonly property real inkMid: ic.ascent + (ink.tightBoundingRect.y + ink.tightBoundingRect.height / 2) * root.size / 100

    implicitWidth: glyph.implicitWidth
    implicitHeight: 38

    Icon {
        id: glyph
        y: root.capMid - root.inkMid
        name: root.name
        size: root.size
        color: root.color
        verticalAlignment: Text.AlignTop
        Behavior on color { ColorAnimation { duration: 200 } }
    }
}
