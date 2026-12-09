import QtQuick
import QtQuick.Effects

Item {
    id: root

    property Item target
    readonly property int pad: 14

    x: target ? target.x : 0
    y: target ? target.y : 0
    width: target ? target.width : 0
    height: target ? target.height : 0
    visible: target !== null && target.visible && target.opacity > 0
    opacity: target ? target.opacity : 1

    ShaderEffectSource {
        id: src
        x: -root.pad
        y: -root.pad
        width: root.width + 2 * root.pad
        height: root.height + 2 * root.pad
        sourceItem: root.target
        sourceRect: Qt.rect(-root.pad, -root.pad, width, height)
        visible: false
    }

    component Cast: MultiEffect {
        x: -root.pad
        width: src.width
        height: src.height
        source: src
        autoPaddingEnabled: false
        blurEnabled: true
        blur: 1
        brightness: -1
    }

    Cast {
        y: 4 - root.pad
        blurMax: 12
        opacity: .6
    }

    Cast {
        y: 2 - root.pad
        blurMax: 4
        opacity: .8
    }
}
