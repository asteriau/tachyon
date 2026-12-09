import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.common
import qs.services
import qs.widgets

Scope {
    id: root

    property string kind: "volume"
    property bool showing: false
    property bool loaded: false
    readonly property real level: kind === "volume" ? (Audio.muted ? 0 : Audio.volume) : Brightness.value

    function show(k: string): void {
        kind = k;
        loaded = true;
        showing = true;
        hide.interval = Config.options.osdTimeout * 1000;
        hide.restart();
    }

    Connections {
        target: Audio
        function onVolumeChanged() {
            if (Audio.armed)
                root.show("volume");
        }
        function onMutedChanged() {
            if (Audio.armed)
                root.show("volume");
        }
    }

    Connections {
        target: Brightness
        function onValueChanged() {
            if (Brightness.probed)
                root.show("brightness");
        }
    }

    Timer {
        id: hide
        onTriggered: {
            root.showing = false;
            unload.restart();
        }
    }

    Timer {
        id: unload
        interval: 300
        onTriggered: if (!root.showing) root.loaded = false
    }

    LazyLoader {
        active: root.loaded

        PanelWindow {
            id: win

            readonly property bool atTop: Config.options.barPos === "top"

            screen: Screens.list.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Screens.list[0]
            anchors.bottom: !atTop
            anchors.top: atTop
            margins.bottom: 38 + 10 - 20
            margins.top: 38 + 10 - 20
            exclusionMode: ExclusionMode.Ignore
            implicitWidth: 228 + 40
            implicitHeight: 40 + 40
            color: "transparent"
            mask: Region {}
            WlrLayershell.namespace: "tachyon-osd"
            WlrLayershell.layer: WlrLayer.Overlay

            Panel {
                x: 20
                y: 20
                width: 228
                height: 40
                radius: 20
                opacity: root.showing ? 1 : 0
                scale: root.showing ? 1 : .92
                transformOrigin: win.atTop ? Item.Top : Item.Bottom
                transform: Translate {
                    y: root.showing ? 0 : (win.atTop ? -16 : 16)
                    Behavior on y { NumberAnimation { duration: root.showing ? 300 : 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.ease } }
                }

                Behavior on opacity { NumberAnimation { duration: root.showing ? 250 : 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.ease } }
                Behavior on scale { NumberAnimation { duration: root.showing ? 300 : 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.ease } }

                Icon {
                    x: 8
                    width: 24
                    height: 40
                    size: 22
                    style: Text.Normal
                    name: root.kind === "brightness" ? "light_mode" : root.level <= 0 ? "volume_off" : "volume_up"
                }

                Item {
                    id: track
                    x: 44
                    y: 18
                    width: 140
                    height: 4

                    readonly property real f: Math.max(0, Math.min(1, root.level))

                    Rectangle {
                        width: track.width * track.f
                        height: 4
                        radius: 2
                        color: Theme.c.accent
                        Behavior on width { NumberAnimation { duration: 150; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.ease } }
                    }

                    Rectangle {
                        x: track.width - width
                        width: Math.max(0, track.width * (1 - track.f) - 4)
                        height: 4
                        radius: 2
                        color: Theme.alpha(Theme.c.accent, .2)
                        Behavior on width { NumberAnimation { duration: 150; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.ease } }
                    }
                }

                Label {
                    x: 196
                    width: 24
                    height: 40
                    style: Text.Normal
                    horizontalAlignment: Text.AlignHCenter
                    text: Math.round(root.level * 100)
                }
            }
        }
    }
}
