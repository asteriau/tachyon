import QtQuick
import qs.common

Text {
    property string name
    property real size: 16
    property real fill: 0

    text: name
    color: Theme.c.fg
    font.family: Theme.fontIcon
    font.pixelSize: size
    font.variableAxes: ({ "FILL": fill, "opsz": Math.max(20, Math.min(48, size)), "wght": 400 })
    renderType: fill > 0 ? Text.CurveRendering : Text.NativeRendering
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
}
