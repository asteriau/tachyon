import QtQuick

Item {
    id: root

    required property Item source
    property real radius: 28
    property real sat: 1
    property int scaleDown: 4
    property bool hideSource: true
    readonly property int sw: Math.max(1, Math.round(width / scaleDown))
    readonly property int sh: Math.max(1, Math.round(height / scaleDown))
    readonly property real s2: Math.max(0.5, 2 * Math.pow(radius / scaleDown, 2))

    ShaderEffectSource {
        id: small
        sourceItem: root.source
        textureSize: Qt.size(root.sw, root.sh)
        hideSource: root.hideSource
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
        property real s2: root.s2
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
        property real sat: root.sat
        property real s2: root.s2
        fragmentShader: Qt.resolvedUrl("../shaders/blur.frag.qsb")
    }

    ShaderEffectSource {
        anchors.fill: parent
        sourceItem: down
        hideSource: true
        smooth: true
    }
}
