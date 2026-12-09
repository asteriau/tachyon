import QtQuick
import QtQuick.Effects
import qs.common

Item {
    id: root

    property real radius: 10
    property color color: Theme.c.bg
    property real blur: 18
    property color shadow: Theme.light ? Qt.rgba(.08, .08, .08, .18) : Qt.rgba(.04, .04, .04, .45)
    default property alias content: body.data

    RectangularShadow {
        anchors.fill: parent
        radius: root.radius
        blur: root.blur
        color: root.shadow
    }

    Rectangle {
        id: body
        anchors.fill: parent
        radius: root.radius
        color: root.color
    }
}
