import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import Quickshell.Widgets
import qs.common
import qs.core
import qs.services
import qs.widgets

Scope {
    id: root

    property bool loaded: false

    Connections {
        target: ShellState
        function onPlayerChanged() {
            if (ShellState.player)
                root.loaded = true;
            else
                unload.restart();
        }
    }

    Connections {
        target: Players
        function onActiveChanged() {
            if (!Players.active)
                ShellState.player = false;
        }
    }

    Timer {
        id: unload
        interval: 260
        onTriggered: if (!ShellState.player) root.loaded = false
    }

    function time(s: real): string {
        s = Math.max(0, Math.floor(s));
        const m = Math.floor(s / 60), r = s % 60;
        return m + ":" + (r < 10 ? "0" : "") + r;
    }

    LazyLoader {
        active: root.loaded

        Sheet {
            id: win

            readonly property MprisPlayer p: Players.active
            readonly property bool paused: !(p?.isPlaying ?? false)
            readonly property real length: p?.length ?? 0
            property real dragAt: -1
            readonly property real at: dragAt >= 0 ? dragAt : length > 0 ? (p?.position ?? 0) / length : 0

            name: "player"
            centered: true
            want: ShellState.player
            source: "song"
            sheetWidth: 400
            fullH: 120
            onDismissed: ShellState.player = false

            Timer {
                running: win.open && !win.paused
                interval: 1000
                repeat: true
                triggeredOnStart: true
                onTriggered: win.p?.positionChanged()
            }

            component Fx: NumberAnimation {
                duration: 250
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curves.effects
            }

            Item {
                anchors.fill: parent
                focus: true
                Keys.onEscapePressed: ShellState.player = false
                Keys.onSpacePressed: win.p?.togglePlaying()

                Item {
                    x: 24
                    y: 18
                    width: 36
                    height: 36

                    ClippingRectangle {
                        anchors.fill: parent
                        radius: 8
                        color: Theme.c.p3
                        opacity: win.paused ? .45 : 1
                        Behavior on opacity { Fx {} }

                        Image {
                            id: art
                            anchors.fill: parent
                            source: win.p?.trackArtUrl ?? ""
                            sourceSize: Qt.size(72, 72)
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            visible: !win.paused
                        }

                        ShaderEffect {
                            anchors.fill: parent
                            visible: win.paused
                            property var source: art
                            fragmentShader: Qt.resolvedUrl("../shaders/grey.frag.qsb")
                        }
                    }

                    Rectangle {
                        readonly property string icon: {
                            const e = DesktopEntries.heuristicLookup(win.p?.desktopEntry || win.p?.identity || "");
                            return e ? Quickshell.iconPath(e.icon, true) : "";
                        }

                        visible: icon !== ""
                        x: 22
                        y: 22
                        width: 19
                        height: 19
                        radius: 9.5
                        color: Theme.c.bg

                        IconImage {
                            anchors.centerIn: parent
                            implicitSize: 16
                            source: parent.icon
                        }
                    }
                }

                Column {
                    x: 72
                    y: 18
                    width: 380 - 72 - controls.width - 8 + 10
                    height: 36

                    Label {
                        width: parent.width
                        height: 20
                        style: Text.Normal
                        weight: 560
                        elide: Text.ElideRight
                        text: win.p?.trackTitle ?? ""
                        color: win.paused ? Theme.c.fg2 : Theme.c.fg
                        Behavior on color { ColorAnimation { duration: 250 } }
                    }

                    Label {
                        width: parent.width
                        height: 18
                        size: 14
                        style: Text.Normal
                        elide: Text.ElideRight
                        text: win.p?.trackArtist ?? ""
                        color: Theme.c.fg2
                    }
                }

                Row {
                    id: controls

                    anchors.right: parent.right
                    anchors.rightMargin: 18
                    y: 14

                    Control {
                        glyph: "fast_rewind"
                        enabled: win.p?.canGoPrevious ?? false
                        onPicked: win.p.previous()
                    }

                    Control {
                        big: true
                        glyph: win.paused ? "play_arrow" : "pause"
                        onPicked: win.p?.togglePlaying()
                    }

                    Control {
                        glyph: "fast_forward"
                        enabled: win.p?.canGoNext ?? false
                        onPicked: win.p.next()
                    }
                }

                Item {
                    x: 24
                    y: 66
                    width: 370
                    height: 44

                    readonly property color ink: win.paused ? Theme.c.fg3 : Theme.c.accent

                    Label {
                        width: 36
                        height: 44
                        size: 14
                        style: Text.Normal
                        horizontalAlignment: Text.AlignHCenter
                        color: win.paused ? Theme.c.fg3 : Theme.c.fg2
                        text: root.time(win.at * win.length)
                    }

                    Item {
                        id: track

                        x: 48
                        y: 10
                        width: parent.width - 96
                        height: 24

                        Rectangle {
                            y: 10
                            width: Math.max(0, (track.width - 4) * win.at - 4)
                            height: 4
                            radius: 2
                            color: track.parent.ink
                            Behavior on color { ColorAnimation { duration: 250 } }
                        }

                        Rectangle {
                            x: (track.width - 4) * win.at
                            y: 4
                            width: 4
                            height: 16
                            radius: 2
                            color: track.parent.ink
                            Behavior on color { ColorAnimation { duration: 250 } }
                        }

                        Rectangle {
                            x: track.width - width
                            y: 10
                            width: Math.max(0, (track.width - 4) * (1 - win.at) - 4)
                            height: 4
                            radius: 2
                            color: Theme.alpha(track.parent.ink, .2)
                        }

                        MouseArea {
                            anchors.fill: parent
                            enabled: win.p?.canSeek ?? false
                            cursorShape: Qt.PointingHandCursor
                            preventStealing: true
                            function at(x: real): real {
                                return Math.max(0, Math.min(1, (x - 2) / (track.width - 4)));
                            }
                            onPressed: e => win.dragAt = at(e.x)
                            onPositionChanged: e => {
                                if (pressed)
                                    win.dragAt = at(e.x);
                            }
                            onReleased: {
                                if (win.p && win.dragAt >= 0)
                                    win.p.position = win.dragAt * win.length;
                                win.dragAt = -1;
                            }
                        }
                    }

                    Label {
                        x: parent.width - 36
                        width: 36
                        height: 44
                        size: 14
                        style: Text.Normal
                        horizontalAlignment: Text.AlignHCenter
                        color: win.paused ? Theme.c.fg3 : Theme.c.fg2
                        text: root.time(win.length)
                    }
                }
            }
        }
    }

    component Control: Item {
        id: c

        property string glyph
        property bool big

        signal picked

        width: big ? 44 : 36
        height: 44
        opacity: enabled ? 1 : .4

        Rectangle {
            anchors.centerIn: parent
            width: parent.width
            height: c.big ? 44 : 36
            radius: 8
            color: Theme.c.p3
            opacity: h.hovered ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 200 } }
        }

        Icon {
            anchors.centerIn: parent
            name: c.glyph
            size: c.big ? 32 : 24
            fill: 1
            style: Text.Normal
            scale: t.pressed ? .94 : 1
            Behavior on scale { NumberAnimation { duration: 120 } }
        }

        HoverHandler {
            id: h
            cursorShape: Qt.PointingHandCursor
        }

        TapHandler {
            id: t
            onTapped: c.picked()
        }
    }
}
