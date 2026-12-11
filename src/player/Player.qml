import QtQuick
import QtQuick.Effects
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

    Timer {
        running: true
        interval: 800
        onTriggered: root.loaded = true
    }

    Connections {
        target: ShellState
        function onPlayerChanged() {
            if (ShellState.player)
                root.loaded = true;
        }
    }

    Connections {
        target: Players
        function onActiveChanged() {
            if (!Players.active)
                ShellState.player = false;
        }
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
            readonly property string title: p?.trackTitle ?? ""
            readonly property string artist: p?.trackArtist ?? ""
            readonly property string artUrl: p?.trackArtUrl ?? ""
            property string shownTitle: title
            property string shownArtist: artist
            property real words: 1

            onTitleChanged: {
                if (shownTitle === "" || !shown) {
                    swap.stop();
                    words = 1;
                    shownTitle = title;
                    shownArtist = artist;
                } else {
                    swap.restart();
                }
            }
            onArtistChanged: if (!swap.running && title === shownTitle) shownArtist = artist
            onArtUrlChanged: covers.show(artUrl)

            SequentialAnimation {
                id: swap
                NumberAnimation {
                    target: win
                    property: "words"
                    to: 0
                    duration: 110
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.curves.exit
                }
                ScriptAction {
                    script: {
                        win.shownTitle = win.title;
                        win.shownArtist = win.artist;
                    }
                }
                NumberAnimation {
                    target: win
                    property: "words"
                    to: 1
                    duration: 220
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.curves.effects
                }
            }
            property real sent: -1
            readonly property real at: dragAt >= 0 ? dragAt : length > 0 ? (p?.position ?? 0) / length : 0

            name: "player"
            centered: true
            floating: true
            want: ShellState.player
            source: "song"
            sheetWidth: 400
            fullH: 120
            onDismissed: ShellState.player = false

            function seek(): void {
                if (!p || dragAt < 0 || dragAt === sent)
                    return;
                sent = dragAt;
                p.position = dragAt * length;
            }

            Timer {
                id: seekGate
                interval: 100
                repeat: true
                onTriggered: win.seek()
            }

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

            component Marquee: Item {
                id: mq

                property string text
                property color color
                property real size: 15
                property real weight: 410
                readonly property bool over: first.implicitWidth > width
                readonly property bool go: over && win.open
                property bool moving: false
                property real lead: moving ? 24 : 0

                Behavior on lead {
                    NumberAnimation {
                        duration: 300
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Theme.curves.effects
                    }
                }

                function sync(): void {
                    run.stop();
                    moving = false;
                    line.x = 0;
                    if (go)
                        run.start();
                }

                width: parent.width
                clip: true
                layer.enabled: over
                layer.effect: ShaderEffect {
                    property real lo: mq.lead / mq.width
                    property real hi: 24 / mq.width
                    fragmentShader: Qt.resolvedUrl("../shaders/edges.frag.qsb")
                }
                onTextChanged: sync()
                onGoChanged: sync()

                Row {
                    id: line

                    height: parent.height
                    spacing: 20

                    Label {
                        id: first
                        height: parent.height
                        size: mq.size
                        weight: mq.weight
                        style: Text.Normal
                        color: mq.color
                        text: mq.text
                    }

                    Label {
                        visible: mq.over
                        height: parent.height
                        size: mq.size
                        weight: mq.weight
                        style: Text.Normal
                        color: mq.color
                        text: mq.text
                    }
                }

                SequentialAnimation {
                    id: run

                    PauseAnimation { duration: 3000 }

                    ScriptAction {
                        script: mq.moving = true
                    }

                    NumberAnimation {
                        target: line
                        property: "x"
                        from: 0
                        to: -(first.implicitWidth + 20)
                        duration: first.implicitWidth / 30 * 1000
                        loops: Animation.Infinite
                    }
                }
            }

            Item {
                anchors.fill: parent
                focus: true
                Keys.onEscapePressed: ShellState.player = false
                Keys.onSpacePressed: win.p?.togglePlaying()

                Item {
                    x: 24
                    y: 22
                    width: 36
                    height: 36

                    ClippingRectangle {
                        anchors.fill: parent
                        radius: 8
                        color: Theme.c.p3
                        opacity: win.paused ? .45 : 1
                        Behavior on opacity { Fx {} }

                        Item {
                            id: covers

                            property int front: 0

                            function show(url: string): void {
                                const top = front === 0 ? coverA : coverB;
                                const back = front === 0 ? coverB : coverA;
                                if (top.source.toString() === url)
                                    return;
                                if (!win.shown || top.source.toString() === "") {
                                    fade.stop();
                                    top.source = url;
                                    top.opacity = 1;
                                    back.opacity = 0;
                                    return;
                                }
                                back.opacity = 0;
                                back.z = 1;
                                top.z = 0;
                                back.source = url;
                                front = 1 - front;
                                if (back.status === Image.Ready)
                                    fade.begin(back);
                            }

                            anchors.fill: parent
                            Component.onCompleted: coverA.source = win.artUrl

                            component Cover: Image {
                                anchors.fill: parent
                                sourceSize: Qt.size(72, 72)
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                onStatusChanged: if (status === Image.Ready && z === 1 && opacity === 0) fade.begin(this)
                            }

                            Cover {
                                id: coverA
                                z: 1
                            }

                            Cover {
                                id: coverB
                                opacity: 0
                            }

                            NumberAnimation {
                                id: fade

                                function begin(it: Item): void {
                                    stop();
                                    target = it;
                                    start();
                                }

                                property: "opacity"
                                from: 0
                                to: 1
                                duration: 320
                                easing.type: Easing.BezierSpline
                                easing.bezierCurve: Theme.curves.effects
                            }
                        }

                        ShaderEffect {
                            anchors.fill: parent
                            visible: opacity > 0
                            opacity: win.paused ? 1 : 0
                            Behavior on opacity { Fx {} }
                            property var source: ShaderEffectSource {
                                sourceItem: covers
                                hideSource: false
                            }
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
                    y: 18 + (44 - 21 - 19.6) / 2
                    width: 182

                    Marquee {
                        height: 21
                        weight: 560
                        text: win.shownTitle
                        opacity: win.words
                        color: win.paused ? Theme.c.fg2 : Theme.c.fg
                        Behavior on color { ColorAnimation { duration: 250; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.effects } }
                    }

                    Marquee {
                        height: 19.6
                        size: 14
                        text: win.shownArtist
                        opacity: win.words
                        color: Theme.c.fg2
                    }
                }

                Row {
                    anchors.right: parent.right
                    anchors.rightMargin: 18
                    y: 18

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
                    width: 358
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
                            color: Theme.alpha(track.parent.ink, win.paused ? .22 : .2)
                        }

                        MouseArea {
                            anchors.fill: parent
                            enabled: win.p?.canSeek ?? false
                            cursorShape: Qt.PointingHandCursor
                            preventStealing: true
                            function at(x: real): real {
                                return Math.max(0, Math.min(1, (x - 2) / (track.width - 4)));
                            }
                            onPressed: e => {
                                win.dragAt = at(e.x);
                                win.seek();
                                seekGate.start();
                            }
                            onPositionChanged: e => {
                                if (pressed)
                                    win.dragAt = at(e.x);
                            }
                            onReleased: {
                                seekGate.stop();
                                win.seek();
                                win.dragAt = -1;
                                win.sent = -1;
                            }
                            onCanceled: {
                                seekGate.stop();
                                win.dragAt = -1;
                                win.sent = -1;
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

        onGlyphChanged: swap.restart()

        Rectangle {
            anchors.centerIn: parent
            width: parent.width
            height: c.big ? 44 : 36
            radius: 8
            color: Theme.c.p3
            opacity: h.hovered ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.ease } }
        }

        Item {
            id: pop

            property real haze: 0

            anchors.fill: parent
            layer.enabled: haze > 0
            layer.effect: MultiEffect {
                blurEnabled: true
                blurMax: 4
                blur: pop.haze / 2
            }

            Icon {
                anchors.centerIn: parent
                name: c.glyph
                size: c.big ? 32 : 24
                fill: 1
                style: Text.Normal
                scale: t.pressed ? .94 : 1
                Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.ease } }
            }

            ParallelAnimation {
                id: swap

                NumberAnimation { target: pop; property: "opacity"; from: 0; to: 1; duration: 300; easing.type: Easing.BezierSpline; easing.bezierCurve: [.15, 0, .225, 1, 1, 1] }
                NumberAnimation { target: pop; property: "scale"; from: .6; to: 1; duration: 300; easing.type: Easing.BezierSpline; easing.bezierCurve: [.15, 0, .225, 1, 1, 1] }
                NumberAnimation { target: pop; property: "haze"; from: 1; to: 0; duration: 300; easing.type: Easing.BezierSpline; easing.bezierCurve: [.15, 0, .225, 1, 1, 1] }
            }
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
