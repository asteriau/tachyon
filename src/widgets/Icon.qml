import QtQuick
import qs.common

Text {
    id: root

    property string name
    property real size: 16
    property real fill: 0

    text: name
    color: Theme.c.fg
    font.family: Theme.fontIcon
    font.pixelSize: size
    font.variableAxes: ({ "FILL": fill, "opsz": Math.max(20, Math.min(48, size)), "wght": 400 })
    renderType: Text.NativeRendering
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter

    readonly property string fillFamily: size < 30 ? "Tachyon Symbols Fill 20" : "Tachyon Symbols Fill 40"

    Text {
        anchors.fill: parent
        visible: root.fill > 0
        opacity: root.fill
        text: root.name
        color: root.color
        font.family: root.fillFamily
        font.pixelSize: root.size
        renderType: Text.NativeRendering
        horizontalAlignment: root.horizontalAlignment
        verticalAlignment: root.verticalAlignment
    }

    // Hidden twin of the glyph, outline and fill, that casts the shadow.
    Item {
        id: twin
        anchors.fill: parent
        visible: false

        Text {
            anchors.fill: parent
            opacity: 1 - root.fill
            text: root.text
            color: "black"
            font: root.font
            renderType: Text.NativeRendering
            horizontalAlignment: root.horizontalAlignment
            verticalAlignment: root.verticalAlignment
        }

        Text {
            anchors.fill: parent
            visible: root.fill > 0
            opacity: root.fill
            text: root.text
            color: "black"
            font.family: root.fillFamily
            font.pixelSize: root.size
            renderType: Text.NativeRendering
            horizontalAlignment: root.horizontalAlignment
            verticalAlignment: root.verticalAlignment
        }
    }

    Cast {
        source: twin
        z: -1
        size: root.size
        ink: root.color
    }
}
