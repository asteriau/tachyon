import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.common

Item {
    id: root

    required property var screen
    property bool shown: false
    readonly property bool ready: cap.hasContent
    readonly property int sw: Math.max(1, Math.round(width / 4))
    readonly property int sh: Math.max(1, Math.round(height / 4))

    ScreencopyView {
        id: cap
        anchors.fill: parent
        captureSource: root.screen
        live: false
        paintCursor: false
        visible: false
    }

    ShaderEffectSource {
        id: small
        sourceItem: cap
        textureSize: Qt.size(root.sw, root.sh)
        hideSource: true
        visible: false
    }

    ShaderEffect {
        id: across
        width: root.sw
        height: root.sh
        visible: false
        property var source: small
        property vector2d dir: Qt.vector2d(1 / root.sw, 0)
        property real sat: 1
        fragmentShader: Qt.resolvedUrl("../shaders/blur.frag.qsb")
    }

    ShaderEffectSource {
        id: acrossTex
        sourceItem: across
        hideSource: true
        visible: false
    }

    ShaderEffect {
        id: down
        width: root.sw
        height: root.sh
        visible: false
        property var source: acrossTex
        property vector2d dir: Qt.vector2d(0, 1 / root.sh)
        property real sat: 0.9
        fragmentShader: Qt.resolvedUrl("../shaders/blur.frag.qsb")
    }

    ShaderEffectSource {
        anchors.fill: parent
        sourceItem: down
        hideSource: true
        smooth: true
        opacity: root.shown && root.ready ? 1 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: root.shown ? 300 : 160
                easing.type: Easing.BezierSpline
                easing.bezierCurve: root.shown ? Theme.curves.ease : Theme.curves.acc
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.alpha(Theme.c.bg, 0.62)
        opacity: root.shown && root.ready ? 1 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: root.shown ? 220 : 160
                easing.type: Easing.BezierSpline
                easing.bezierCurve: root.shown ? Theme.curves.ease : Theme.curves.acc
            }
        }
    }
}
