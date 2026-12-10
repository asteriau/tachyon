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

    readonly property var acts: [
        { n: "Lock", ic: 0xe88d, run: () => Session.lock() },
        { n: "Sleep", ic: 0xe51c, run: () => Session.sleep() },
        { n: "Log out", ic: 0xe9ba, run: () => Session.logout() },
        { n: "Task manager", ic: 0xf8a5, run: () => Session.taskManager() },
        { n: "Hibernate", ic: 0xf001, run: () => Session.hibernate() },
        { n: "Shut down", ic: 0xe8ac, run: () => Session.poweroff() },
        { n: "Restart", ic: 0xf053, run: () => Session.reboot() },
        { n: "Restart to firmware", ic: 0xe8b9, run: () => Session.firmware() }
    ]

    PanelWindow {
        id: win

        property bool shown: false
        property int fi: 0
        property int pressed: -1

        function pick(i: int): void {
            if (pressed !== -1)
                return;
            fi = i;
            pressed = i;
            fire.restart();
        }

        screen: Screens.list.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Screens.list[0]
        anchors.left: true
        anchors.right: true
        anchors.top: true
        anchors.bottom: true
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        property bool lingering: false
        visible: ShellState.session || lingering
        WlrLayershell.namespace: "tachyon-session"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: ShellState.session ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        onVisibleChanged: {
            if (visible) {
                lingering = true;
                fi = 0;
                pressed = -1;
            }
        }

        Connections {
            target: ShellState
            function onSessionChanged() {
                if (!ShellState.session) {
                    win.shown = false;
                    gone.restart();
                } else if (back.item?.ready) {
                    win.shown = true;
                }
            }
        }

        Timer {
            id: gone
            interval: 200
            onTriggered: win.lingering = ShellState.session
        }

        Timer {
            id: fire
            interval: 110
            onTriggered: {
                const a = root.acts[win.pressed];
                ShellState.session = false;
                a.run();
            }
        }

        Loader {
            id: back
            anchors.fill: parent
            active: win.visible
            sourceComponent: Backdrop {
                screen: win.screen
                shown: ShellState.session
                onReadyChanged: if (ready && ShellState.session) win.shown = true
            }
        }

        MouseArea {
            anchors.fill: parent
            onPressed: ShellState.session = false
        }

        Item {
            anchors.centerIn: parent
            width: menu.width + 96
            height: menu.height + 96
            opacity: win.shown ? 1 : 0
            scale: win.shown ? 1 : 0.94
            layer.enabled: opacity < 1
            layer.smooth: true

            Behavior on opacity {
                NumberAnimation {
                    duration: win.shown ? 200 : 140
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: win.shown ? Theme.curves.ease : Theme.curves.acc
                }
            }

            Behavior on scale {
                NumberAnimation {
                    duration: win.shown ? 420 : 180
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: win.shown ? Theme.curves.dec : Theme.curves.acc
                }
            }

            Column {
                id: menu
                x: 48
                y: 48
                focus: true

                Keys.onPressed: e => {
                    if (win.pressed !== -1)
                        return;
                    const d = { [Qt.Key_Left]: -1, [Qt.Key_Right]: 1, [Qt.Key_Up]: -4, [Qt.Key_Down]: 4 }[e.key];
                    if (e.key === Qt.Key_Escape)
                        ShellState.session = false;
                    else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space)
                        win.pick(win.fi);
                    else if (d !== undefined)
                        win.fi = (win.fi + d + 8) % 8;
                    else
                        return;
                    e.accepted = true;
                }

                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    size: 30
                    text: "Session"
                    font.letterSpacing: -0.3
                    height: 33
                }

                Item {
                    width: 1
                    height: 8
                }

                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    size: 14
                    color: Theme.c.fg2
                    text: "Arrow keys to move, Enter to choose, Esc to cancel"
                    height: 18
                }

                Item {
                    width: 1
                    height: 26
                }

                Grid {
                    columns: 4
                    spacing: 14

                    Repeater {
                        model: root.acts

                        Slab {
                            id: act
                            required property var modelData
                            required property int index
                            readonly property bool lit: win.fi === index
                            width: 104
                            height: 104
                            radius: 30
                            color: lit ? Theme.c.p4 : Theme.c.bg
                            scale: win.pressed === index ? 0.95 : 1

                            Behavior on color {
                                ColorAnimation {
                                    duration: 200
                                    easing.type: Easing.BezierSpline
                                    easing.bezierCurve: Theme.curves.ease
                                }
                            }

                            Behavior on scale {
                                NumberAnimation {
                                    duration: win.pressed === act.index ? 80 : 300
                                    easing.type: Easing.BezierSpline
                                    easing.bezierCurve: Theme.curves.dec
                                }
                            }

                            Icon {
                                anchors.centerIn: parent
                                name: String.fromCodePoint(act.modelData.ic)
                                size: 36
                                fill: act.lit ? 1 : 0
                                color: act.lit ? Theme.c.fg : Theme.c.fg2

                                Behavior on fill {
                                    NumberAnimation {
                                        duration: 200
                                        easing.type: Easing.BezierSpline
                                        easing.bezierCurve: Theme.curves.ease
                                    }
                                }

                                Behavior on color {
                                    ColorAnimation {
                                        duration: 200
                                        easing.type: Easing.BezierSpline
                                        easing.bezierCurve: Theme.curves.ease
                                    }
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onEntered: if (win.pressed === -1) win.fi = act.index
                                onClicked: win.pick(act.index)
                            }
                        }
                    }
                }

                Item {
                    width: 1
                    height: 22
                }

                Slab {
                    id: tag
                    property bool flip: false
                    property string a: ""
                    property string b: ""
                    readonly property string now: root.acts[win.fi].n
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: (flip ? lb.implicitWidth : la.implicitWidth) + 32
                    height: 36
                    radius: 18
                    clipContent: true

                    onNowChanged: {
                        if (flip)
                            a = now;
                        else
                            b = now;
                        flip = !flip;
                    }
                    Component.onCompleted: a = now

                    Behavior on width {
                        enabled: win.shown
                        NumberAnimation {
                            duration: 340
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: Theme.curves.dec
                        }
                    }

                    Label {
                        id: la
                        anchors.centerIn: parent
                        text: tag.a
                        opacity: tag.flip ? 0 : 1
                        Behavior on opacity {
                            NumberAnimation {
                                duration: 180
                                easing.type: Easing.BezierSpline
                                easing.bezierCurve: Theme.curves.ease
                            }
                        }
                    }

                    Label {
                        id: lb
                        anchors.centerIn: parent
                        text: tag.b
                        opacity: tag.flip ? 1 : 0
                        Behavior on opacity {
                            NumberAnimation {
                                duration: 180
                                easing.type: Easing.BezierSpline
                                easing.bezierCurve: Theme.curves.ease
                            }
                        }
                    }
                }
            }
        }
    }
}
