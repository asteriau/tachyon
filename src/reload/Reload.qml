import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.common
import qs.services
import qs.widgets

Scope {
    id: root

    property bool ok: true
    property string error: ""
    property bool on: false
    property bool lingering: false
    onOnChanged: if (on) lingering = true
    property int serial: 0

    function show(good: bool, err: string): void {
        ok = good;
        error = err;
        on = true;
        serial++;
    }

    Connections {
        target: Quickshell
        function onReloadCompleted() {
            root.show(true, "");
        }
        function onReloadFailed(errorString: string) {
            root.show(false, errorString);
        }
    }

    Timer {
        id: gone
        interval: 180
        onTriggered: root.lingering = root.on
    }

    LazyLoader {
        active: root.on || root.lingering

        PanelWindow {
            id: win

            screen: Screens.list.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Screens.list[0]
            anchors.top: true
            margins.top: Config.options.barPos === "top" ? 38 : 0
            exclusionMode: ExclusionMode.Ignore
            implicitWidth: pop.width + 48
            implicitHeight: pop.height + 6 + 36
            color: "transparent"
            WlrLayershell.namespace: "tachyon-reload"
            WlrLayershell.layer: WlrLayer.Overlay
            mask: Region {
                item: pop
            }

            property bool shown: false

            Component.onCompleted: {
                shown = Qt.binding(() => root.on);
                drain.restart();
            }

            Connections {
                target: root
                function onSerialChanged() {
                    drain.restart();
                }
                function onOnChanged() {
                    if (!root.on)
                        gone.restart();
                }
            }

            Slab {
                id: pop
                x: 24
                y: 6 + (win.shown ? 0 : -12)
                width: col.implicitWidth + 30
                height: col.implicitHeight + 10 + 25
                radius: 12
                opacity: win.shown ? 1 : 0

                Behavior on opacity {
                    NumberAnimation {
                        duration: win.shown ? 200 : 180
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: win.shown ? Theme.curves.ease : Theme.curves.acc
                    }
                }

                Behavior on y {
                    NumberAnimation {
                        duration: win.shown ? 350 : 180
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: win.shown ? Theme.curves.dec : Theme.curves.acc
                    }
                }

                Column {
                    id: col
                    x: 15
                    y: 10
                    spacing: 10

                    Label {
                        anchors.horizontalCenter: parent.horizontalCenter
                        size: 18.5
                        weight: 450
                        text: root.ok ? "Quickshell reloaded" : "Quickshell: Reload failed"
                    }

                    Text {
                        visible: !root.ok
                        text: root.error.trim()
                        color: Theme.c.fg2
                        font.family: Theme.fontMono
                        font.pixelSize: 14
                        lineHeightMode: Text.FixedHeight
                        lineHeight: 21
                        renderType: Text.NativeRendering

                        TextCast {}
                    }
                }

                Rectangle {
                    x: 10
                    width: parent.width - 20
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 10
                    height: 5
                    radius: 2.5
                    color: Theme.alpha(root.ok ? Theme.c.accent : Theme.c.red, 0.22)

                    Rectangle {
                        id: left
                        property real f: 1
                        width: parent.width * f
                        height: 5
                        radius: 2.5
                        color: root.ok ? Theme.c.accent : Theme.c.red
                    }
                }

                NumberAnimation {
                    id: drain
                    target: left
                    property: "f"
                    from: 1
                    to: 0
                    duration: root.ok ? 1000 : 10000
                    paused: running && hover.hovered
                    onFinished: root.on = false
                }

                HoverHandler {
                    id: hover
                }

                TapHandler {
                    onTapped: root.on = false
                }
            }
        }
    }
}
