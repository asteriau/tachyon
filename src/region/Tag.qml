import QtQuick
import qs.widgets

Slab {
    property alias text: label.text

    width: label.implicitWidth + 20
    height: 28
    radius: 8

    Label {
        id: label
        anchors.centerIn: parent
        size: 13
        weight: 450
    }
}
