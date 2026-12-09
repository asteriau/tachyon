import QtQuick
import QtQuick.Effects

Item {
    id: root

    property Item target

    x: target ? target.x : 0
    y: target ? target.y : 0
    width: target ? target.width : 0
    height: target ? target.height : 0
    visible: target !== null && target.visible && target.opacity > 0
    opacity: target ? target.opacity : 1

    ShaderEffectSource {
        id: src
        anchors.fill: parent
        sourceItem: root.target
        visible: false
    }

    component Cast: MultiEffect {
        x: 0
        width: root.width
        height: root.height
        source: src
        blurEnabled: true
        blur: 1
        brightness: -1
    }

    Cast {
        y: 4
        blurMax: 6
        opacity: .6
    }

    Cast {
        y: 2
        blurMax: 2
        opacity: .8
    }
}
