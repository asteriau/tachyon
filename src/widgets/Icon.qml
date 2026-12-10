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

    Text {
        anchors.fill: parent
        visible: root.fill > 0
        opacity: root.fill
        text: root.name
        color: root.color
        font.family: root.size < 30 ? "Tachyon Symbols Fill 20" : "Tachyon Symbols Fill 40"
        font.pixelSize: root.size
        renderType: Text.NativeRendering
        horizontalAlignment: root.horizontalAlignment
        verticalAlignment: root.verticalAlignment
    }
}
