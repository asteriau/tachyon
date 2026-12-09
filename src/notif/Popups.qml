import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.common
import qs.core
import qs.services
import qs.widgets

Scope {
    id: root

    readonly property var groups: Notifs.popups
    readonly property bool live: groups.length > 0 || hold.running

    onGroupsChanged: {
        keys.sync(groups.map(g => g.app));
        if (!groups.length)
            hold.restart();
    }

    Keyed {
        id: keys
    }

    Timer {
        id: hold
        interval: 400
    }

    LazyLoader {
        active: root.live

        PanelWindow {
            id: win

            screen: {
                const o = Config.options;
                const named = o.notifMon && Screens.list.find(s => s.name === o.notifMonName);
                return named || Screens.list.find(s => s.name === Hyprland.focusedMonitor?.name) || Screens.list[0];
            }
            anchors.top: true
            anchors.right: true
            exclusionMode: ExclusionMode.Ignore
            implicitWidth: 380 + 40
            implicitHeight: Math.max(1, list.contentHeight + 40)
            color: "transparent"
            WlrLayershell.namespace: "tachyon-notifications"
            WlrLayershell.layer: WlrLayer.Overlay

            mask: Region {
                item: list
            }

            ListView {
                id: list

                x: 20
                y: 20
                width: 380
                height: contentHeight
                spacing: 10
                interactive: false
                model: keys

                add: Transition {
                    NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 340; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.ease }
                    NumberAnimation { property: "x"; from: 28; to: 0; duration: 340; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.ease }
                }
                remove: Transition {
                    NumberAnimation { property: "opacity"; to: 0; duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.acc }
                    NumberAnimation { property: "x"; to: 28; duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.acc }
                }
                displaced: Transition {
                    NumberAnimation { property: "y"; duration: 400; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.dec }
                }

                delegate: Panel {
                    id: slot

                    required property string key
                    readonly property var group: Notifs.popups.find(g => g.app === key) ?? null

                    width: 380
                    height: card.implicitHeight
                    radius: 10

                    Card {
                        id: card
                        group: slot.group ?? { app: slot.key, items: [{ n: null, time: 0 }] }
                        visible: slot.group !== null
                        onHovered: on => Notifs.hold(slot.key, on)
                    }
                }
            }
        }
    }
}
