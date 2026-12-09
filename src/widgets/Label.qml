import QtQuick
import qs.common

Text {
    property real weight: 450
    property real size: 15

    color: Theme.c.fg
    font.family: Theme.fontUi
    font.pixelSize: size
    font.variableAxes: ({ "wght": weight, "opsz": size })
    renderType: Text.NativeRendering
    style: Theme.light ? Text.Normal : Text.Raised
    styleColor: Qt.rgba(0, 0, 0, .55)
    verticalAlignment: Text.AlignVCenter
}
