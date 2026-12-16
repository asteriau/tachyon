import QtQuick
import qs.common

Text {
    property real weight: 410
    property real size: 15

    color: Theme.c.fg
    font.family: Theme.fontUi
    font.pixelSize: size
    font.variableAxes: ({ "wght": weight, "opsz": size })
    renderType: Text.NativeRendering
    verticalAlignment: Text.AlignVCenter

    TextCast {}
}
