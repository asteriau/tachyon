import QtQuick
import QtQuick.Effects
import qs.common

Item {
    id: root

    property real radius: 18
    property color color: Theme.c.bg
    property bool clipContent: false
    default property alias content: body.data

    RectangularShadow {
        anchors.fill: parent
        anchors.topMargin: 6
        anchors.bottomMargin: -6
        radius: root.radius
        blur: 24
        color: Qt.rgba(0, 0, 0, Theme.light ? 0.22 : 0.45)
    }

    RectangularShadow {
        anchors.fill: parent
        anchors.topMargin: 1
        anchors.bottomMargin: -1
        radius: root.radius
        blur: 3
        color: Qt.rgba(0, 0, 0, Theme.light ? 0.14 : 0.3)
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: -1
        radius: root.radius + 1
        color: Theme.light ? Qt.rgba(21 / 255, 21 / 255, 21 / 255, 0.14) : Qt.rgba(74 / 255, 70 / 255, 68 / 255, 0.6)
    }

    Rectangle {
        id: body
        anchors.fill: parent
        radius: root.radius
        color: root.color
        clip: root.clipContent
    }
}
