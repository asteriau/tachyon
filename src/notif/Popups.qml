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
    property bool live: false
    property real burstAt: 0
    property int burst: 0

    onGroupsChanged: {
        const known = [];
        for (let i = 0; i < keys.count; i++)
            known.push(keys.get(i).key);
        if (groups.some(g => known.indexOf(g.app) === -1)) {
            const t = Date.now();
            burst = t - burstAt < 50 ? burst + 1 : 0;
            if (!burst)
                burstAt = t;
        }
        if (groups.length) {
            hold.stop();
            live = true;
        } else if (live) {
            hold.restart();
        }
        keys.sync(groups.map(g => g.app));
    }

    Keyed {
        id: keys
    }

    Timer {
        id: hold
        interval: 440
        onTriggered: root.live = false
    }

    LazyLoader {
        active: root.live

        PanelWindow {
            id: win

            property real tall: 0
            readonly property real need: list.contentHeight

            onNeedChanged: {
                if (need >= tall) {
                    shrink.stop();
                    tall = need;
                } else {
                    shrink.restart();
                }
            }
            Component.onCompleted: tall = need

            screen: {
                const o = Config.options;
                const named = o.notifMon && Screens.list.find(s => s.name === o.notifMonName);
                return named || Screens.list.find(s => s.name === Hyprland.focusedMonitor?.name) || Screens.list[0];
            }
            anchors.top: true
            anchors.right: true
            exclusionMode: ExclusionMode.Ignore
            implicitWidth: 380 + 40
            implicitHeight: Math.max(1, tall + 40)
            visible: !ShellState.sidebar
            color: "transparent"
            WlrLayershell.namespace: "tachyon-notifications"
            WlrLayershell.layer: WlrLayer.Overlay

            mask: Region {
                item: list
            }

            Timer {
                id: shrink
                interval: 440
                onTriggered: win.tall = win.need
            }

            ListView {
                id: list

                x: 20
                y: 20
                width: 380
                height: win.tall
                spacing: 10
                interactive: false
                model: keys

                populate: arrive
                add: arrive

                Transition {
                    id: arrive
                    SequentialAnimation {
                        PropertyAction { property: "opacity"; value: 0 }
                        PauseAnimation { duration: root.burst * 60 }
                        ParallelAnimation {
                            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 340; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.ease }
                            NumberAnimation { property: "x"; from: 28; to: 0; duration: 340; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.ease }
                        }
                    }
                }
                remove: Transition {
                    NumberAnimation { property: "out"; to: 1; duration: 220; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.ease }
                    NumberAnimation { property: "opacity"; to: 0; duration: 220; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.ease }
                }
                removeDisplaced: Transition {
                    SequentialAnimation {
                        PauseAnimation { duration: 220 }
                        NumberAnimation { property: "y"; duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.ease }
                    }
                }
                displaced: Transition {
                    NumberAnimation { property: "y"; duration: 400; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.dec }
                }

                delegate: Panel {
                    id: slot

                    required property string key
                    readonly property var live: Notifs.popups.find(g => g.app === key) ?? null
                    property var group: null
                    property real out: 0

                    onLiveChanged: {
                        if (live)
                            group = live;
                    }
                    Component.onCompleted: group = live

                    width: 380
                    height: card.implicitHeight
                    radius: 10
                    opacity: card.fade
                    transform: Translate {
                        x: card.dx + slot.out * (440 * card.dir - card.dx)
                    }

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
