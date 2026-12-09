import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.common
import qs.core
import qs.services

PanelWindow {
    required property ShellScreen modelData
    readonly property bool atTop: Config.options.barPos === "top"

    screen: modelData
    anchors.right: true
    anchors.top: atTop
    anchors.bottom: !atTop
    implicitWidth: 2
    implicitHeight: 2
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: !ShellState.sidebar
    WlrLayershell.namespace: "tachyon-corner"
    WlrLayershell.layer: WlrLayer.Overlay

    HoverHandler {
        onHoveredChanged: if (hovered)
            ShellState.sidebar = true
    }

    WheelHandler {
        enabled: Config.options.cornerScroll
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: e => Audio.step(e.angleDelta.y > 0 ? .05 : -.05)
    }
}
