import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.common
import qs.services
import qs.widgets

PanelWindow {
    id: win

    property var flow: null
    readonly property bool want: flow !== null
    property bool shown: false
    property string text: ""
    property bool busy: false
    property bool bad: false
    property int added: 0
    readonly property string prompt: {
        const p = (flow?.inputPrompt ?? "").replace(/[:\s]+$/, "");
        return p || "Password";
    }

    function submit(): void {
        if (busy || !text.length || !flow)
            return;
        busy = true;
        flow.submit(text);
    }

    function cancel(): void {
        if (flow)
            flow.cancelAuthenticationRequest();
    }

    screen: Screens.list.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Screens.list[0]
    anchors.left: true
    anchors.right: true
    anchors.top: true
    anchors.bottom: true
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    property bool lingering: false
    visible: want || lingering
    onVisibleChanged: if (visible) lingering = true
    WlrLayershell.namespace: "tachyon-polkit"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: want ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    onWantChanged: {
        if (want) {
            text = "";
            bad = false;
            busy = false;
            if (back.item?.ready)
                shown = true;
        } else {
            shown = false;
            gone.restart();
        }
    }

    Connections {
        target: win.flow
        ignoreUnknownSignals: true
        function onAuthenticationFailed() {
            win.busy = false;
            win.bad = true;
            win.text = "";
            shake.restart();
        }
        function onIsResponseRequiredChanged() {
            if (win.flow.isResponseRequired)
                win.busy = false;
        }
    }

    Timer {
        id: gone
        interval: 200
        onTriggered: win.lingering = win.want
    }

    Loader {
        id: back
        anchors.fill: parent
        active: win.visible
        sourceComponent: Backdrop {
            screen: win.screen
            shown: win.want
            onReadyChanged: if (ready && win.want) win.shown = true
        }
    }

    MouseArea {
        anchors.fill: parent
    }

    Item {
        anchors.centerIn: parent
        width: 450 + 96
        height: dlg.height + 96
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

        Slab {
            id: dlg
            property real st: 0
            x: 48 + 11 * Math.exp(-st / 0.13) * Math.sin(2 * Math.PI * 8.5 * st)
            y: 48
            width: 450
            height: col.implicitHeight + 24 + 20
            radius: 18
            focus: true

            Keys.onPressed: e => {
                if (win.busy)
                    return;
                if (e.key === Qt.Key_Escape)
                    win.cancel();
                else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter)
                    win.submit();
                else if (e.key === Qt.Key_Backspace) {
                    win.text = win.text.slice(0, -1);
                    win.added = 0;
                    win.bad = false;
                } else if (e.text.length && !(e.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && e.text.charCodeAt(0) >= 32) {
                    win.added = win.text.length + 1;
                    win.text += e.text;
                    win.bad = false;
                } else
                    return;
                e.accepted = true;
            }

            NumberAnimation {
                id: shake
                target: dlg
                property: "st"
                from: 0
                to: 0.56
                duration: 560
                onFinished: dlg.st = 0
            }

            Column {
                id: col
                x: 24
                y: 24
                width: 402

                Icon {
                    anchors.horizontalCenter: parent.horizontalCenter
                    name: String.fromCodePoint(0xe32a)
                    size: 26
                    height: 26
                    color: Theme.c.fg2
                }

                Item {
                    width: 1
                    height: 10
                }

                Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    size: 22
                    font.letterSpacing: -0.11
                    height: 26
                    text: "Authentication"
                }

                Item {
                    width: 1
                    height: 12
                }

                Label {
                    width: parent.width
                    size: 14
                    color: Theme.c.fg2
                    wrapMode: Text.Wrap
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 20.3
                    text: win.flow?.message ?? ""
                    visible: text.length > 0
                }

                Label {
                    width: parent.width
                    size: 14
                    color: win.flow?.supplementaryIsError ? Theme.c.red : Theme.c.fg2
                    wrapMode: Text.Wrap
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 20.3
                    topPadding: 6
                    text: win.flow?.supplementaryMessage ?? ""
                    visible: text.length > 0
                }

                Item {
                    width: 1
                    height: 18
                }

                Rectangle {
                    width: parent.width
                    height: 40
                    radius: 10
                    color: Theme.c.p3

                    Label {
                        x: 14
                        anchors.verticalCenter: parent.verticalCenter
                        size: 14
                        text: win.bad ? "Wrong password" : win.prompt
                        color: win.bad ? Theme.c.red : Theme.c.fg3
                        opacity: win.bad || !win.text.length ? 1 : 0
                        Behavior on opacity {
                            NumberAnimation {
                                duration: 120
                            }
                        }
                    }

                    Row {
                        x: 14
                        height: parent.height
                        visible: !(win.flow?.responseVisible ?? false)

                        Repeater {
                            model: win.text.length

                            Item {
                                id: dot
                                required property int index
                                width: 13
                                height: 40

                                Rectangle {
                                    anchors.centerIn: parent
                                    width: 7
                                    height: 7
                                    radius: 3.5
                                    color: win.busy ? Theme.c.accent : Theme.c.fg
                                    scale: 1
                                    Behavior on color {
                                        ColorAnimation {
                                            duration: 200
                                            easing.type: Easing.BezierSpline
                                            easing.bezierCurve: Theme.curves.ease
                                        }
                                    }
                                    NumberAnimation on scale {
                                        running: dot.index + 1 === win.added
                                        from: 0
                                        to: 1
                                        duration: 220
                                        easing.type: Easing.BezierSpline
                                        easing.bezierCurve: Theme.curves.spatial
                                    }
                                }
                            }
                        }

                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 1.5
                            height: 18
                            radius: 1
                            color: Theme.c.accent
                            visible: !win.bad
                            opacity: win.busy ? 0 : blink.on ? 1 : 0
                            x: win.text.length ? 3 : 0
                        }
                    }

                    Label {
                        x: 14
                        anchors.verticalCenter: parent.verticalCenter
                        size: 14
                        visible: win.flow?.responseVisible ?? false
                        text: win.text
                    }

                    Timer {
                        id: blink
                        property bool on: true
                        interval: 550
                        repeat: true
                        running: win.shown && !win.busy && !win.bad
                        onRunningChanged: on = true
                        onTriggered: on = !on
                    }

                    Connections {
                        target: win
                        function onTextChanged() {
                            blink.on = true;
                            blink.restart();
                        }
                    }
                }

                Item {
                    width: 1
                    height: 18
                }

                Row {
                    anchors.right: parent.right
                    spacing: 6

                    Rectangle {
                        width: cl.implicitWidth + 32
                        height: 34
                        radius: 10
                        color: ch.hovered ? Theme.c.p2 : "transparent"
                        Behavior on color {
                            ColorAnimation {
                                duration: 150
                            }
                        }
                        Label {
                            id: cl
                            anchors.centerIn: parent
                            size: 14
                            text: "Cancel"
                            color: ch.hovered ? Theme.c.fg : Theme.c.fg2
                        }
                        HoverHandler {
                            id: ch
                            cursorShape: Qt.PointingHandCursor
                        }
                        TapHandler {
                            onTapped: win.cancel()
                        }
                    }

                    Rectangle {
                        readonly property bool on: !win.busy && win.text.length > 0
                        width: ol.implicitWidth + 32
                        height: 34
                        radius: 10
                        color: oh.hovered && on ? Qt.tint(Theme.c.p4, Theme.alpha(Theme.c.fg, 0.08)) : Theme.c.p4
                        opacity: on ? 1 : 0.45
                        Behavior on opacity {
                            NumberAnimation {
                                duration: 150
                            }
                        }
                        Label {
                            id: ol
                            anchors.centerIn: parent
                            size: 14
                            text: "OK"
                        }
                        HoverHandler {
                            id: oh
                            cursorShape: parent.on ? Qt.PointingHandCursor : Qt.ArrowCursor
                        }
                        TapHandler {
                            onTapped: win.submit()
                        }
                    }
                }
            }
        }
    }
}
