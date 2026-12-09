import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.common

PanelWindow {
    id: root

    required property ShellScreen modelData
    readonly property string path: Config.options.wallpaper

    screen: modelData
    anchors.left: true
    anchors.right: true
    anchors.top: true
    anchors.bottom: true
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "tachyon-wallpaper"
    color: Theme.c.bg

    Image {
        anchors.fill: parent
        source: root.path ? "file://" + root.path.replace(/^~/, Quickshell.env("HOME")) : ""
        sourceSize: Qt.size(root.modelData.width, root.modelData.height)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
        opacity: status === Image.Ready ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 300; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.ease } }
    }
}
