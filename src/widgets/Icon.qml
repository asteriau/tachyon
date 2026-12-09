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
    font.variableAxes: ({ "FILL": fill, "opsz": 20, "wght": 400 })
    renderType: Text.NativeRendering
    style: Theme.light ? Text.Normal : Text.Raised
    styleColor: Qt.rgba(0, 0, 0, .55)
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
}
