import QtQuick

Rectangle {
    property color base

    width: 36
    gradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop { position: 0; color: Qt.rgba(base.r, base.g, base.b, 0) }
        GradientStop { position: 1; color: base }
    }
}
