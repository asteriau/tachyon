import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import qs.common
import qs.core
import qs.services
import qs.widgets

Scope {
    id: root

    property var pending: null

    function grab(r: var): void {
        pending = r;
        shoot.restart();
    }

    Timer {
        id: shoot
        interval: 220
        onTriggered: {
            const r = root.pending;
            root.pending = null;
            if (!r)
                return;
            if (r.mode === "rec") {
                Recorder.start(r.x, r.y, r.w, r.h);
                return;
            }
            const dir = Config.options.shotPath;
            const file = dir ? Recorder.path(dir, "Screenshot", "png") : "";
            const g = r.x + "," + r.y + " " + r.w + "x" + r.h;
            Quickshell.execDetached(["sh", "-c", file ? "mkdir -p \"$(dirname \"$2\")\" && grim -g \"$1\" - | tee \"$2\" | wl-copy -t image/png" : "grim -g \"$1\" - | wl-copy -t image/png", "sh", g, file]);
        }
    }

    PanelWindow {
        id: win

        property bool shown: false
        property var targets: []
        property var hover: null
        property var box: null
        property bool done: false
        property real px: width / 2
        property real py: height / 2
        property real rounding: 0
        property var drag: null
        readonly property string mode: ShellState.regionMode
        readonly property var hole: box ?? hover
        property var lastHover: null
        onHoverChanged: if (hover) lastHover = hover
        readonly property real ox: screen?.x ?? 0
        readonly property real oy: screen?.y ?? 0

        function hit(x: real, y: real): var {
            return targets.find(t => x >= t.x && x < t.x + t.w && y >= t.y && y < t.y + t.h) ?? null;
        }

        function load(): void {
            const out = [];
            const mon = Hyprland.monitorFor(screen);
            const ws = mon?.activeWorkspace?.id;
            const wins = Hyprland.toplevels.values.map(t => t.lastIpcObject).filter(o => o && o.workspace && o.workspace.id === ws && o.mapped !== false && !o.hidden);
            wins.sort((a, b) => (b.floating ? 1 : 0) - (a.floating ? 1 : 0) || (a.focusHistoryID ?? 99) - (b.focusHistoryID ?? 99));
            for (const o of wins)
                out.push({
                    name: o.class || o.title || "Window",
                    x: o.at[0] - ox,
                    y: o.at[1] - oy,
                    w: o.size[0],
                    h: o.size[1],
                    r: rounding
                });
            if (ShellState.bars.some(b => b.modelData === screen))
                out.unshift({
                    name: "Bar",
                    x: 0,
                    y: Config.options.barPos === "top" ? 0 : height - 38,
                    w: width,
                    h: 38,
                    r: 0
                });
            targets = Config.options.hintWin ? out : [];
            hover = hit(px, py);
        }

        function commit(r: var): void {
            box = r;
            done = true;
            hover = null;
            close.restart();
        }

        screen: Screens.list.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Screens.list[0]
        anchors.left: true
        anchors.right: true
        anchors.top: true
        anchors.bottom: true
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        property bool lingering: false
        visible: ShellState.region || lingering
        onVisibleChanged: if (visible) lingering = true
        WlrLayershell.namespace: "tachyon-region"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: ShellState.region ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        Connections {
            target: ShellState
            function onRegionChanged() {
                if (ShellState.region) {
                    win.box = null;
                    win.done = false;
                    win.drag = null;
                    win.hover = null;
                    win.targets = [];
                    Hyprland.refreshToplevels();
                    roundQ.running = true;
                    Qt.callLater(win.load);
                    win.shown = true;
                    guide.fresh();
                } else {
                    win.shown = false;
                    gone.restart();
                }
            }
        }

        Process {
            id: roundQ
            command: ["hyprctl", "getoption", "decoration:rounding", "-j"]
            stdout: StdioCollector {
                onStreamFinished: {
                    try {
                        win.rounding = JSON.parse(text).int ?? 0;
                    } catch (e) {
                        win.rounding = 0;
                    }
                    win.load();
                }
            }
        }

        Timer {
            id: gone
            interval: 160
            onTriggered: win.lingering = ShellState.region
        }

        Timer {
            id: close
            interval: 160
            onTriggered: {
                const b = win.box;
                ShellState.region = false;
                if (b)
                    root.grab({
                        mode: win.mode,
                        x: Math.round(b.x + win.ox),
                        y: Math.round(b.y + win.oy),
                        w: Math.round(b.w),
                        h: Math.round(b.h)
                    });
            }
        }

        Item {
            id: ui
            anchors.fill: parent
            opacity: win.shown ? 1 : 0
            focus: true

            Behavior on opacity {
                NumberAnimation {
                    duration: win.shown ? 200 : 150
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: win.shown ? Theme.curves.ease : Theme.curves.acc
                }
            }

            Keys.onEscapePressed: ShellState.region = false

            readonly property color veil: Theme.light ? Qt.rgba(232 / 255, 227 / 255, 227 / 255, 0.55) : Qt.rgba(10 / 255, 10 / 255, 10 / 255, 0.45)
            readonly property color line: Theme.light ? "#151515" : "#e8e3e3"
            readonly property color tline: Theme.light ? "#151515" : Theme.c.accent

            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    strokeWidth: -1
                    fillColor: ui.veil
                    fillRule: ShapePath.OddEvenFill

                    PathRectangle {
                        x: 0
                        y: 0
                        width: ui.width
                        height: ui.height
                    }

                    PathRectangle {
                        x: win.hole?.x ?? 0
                        y: win.hole?.y ?? 0
                        width: win.hole?.w ?? 0
                        height: win.hole?.h ?? 0
                        radius: win.hole?.r ?? 0
                    }
                }
            }

            Rectangle {
                id: tgt
                property var t: win.lastHover
                x: t?.x ?? 0
                y: t?.y ?? 0
                width: t?.w ?? 0
                height: t?.h ?? 0
                radius: t?.r ?? 0
                color: "transparent"
                border.width: 2
                border.color: ui.tline
                opacity: win.hover && !win.box ? 1 : 0
                Behavior on opacity {
                    NumberAnimation {
                        duration: 150
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Theme.curves.ease
                    }
                }

                Tag {
                    readonly property bool thin: (tgt.t?.h ?? 0) < 80
                    x: thin ? 0 : 10
                    y: thin ? -height - 8 : 10
                    text: tgt.t?.name ?? ""
                }
            }

            Rectangle {
                x: win.box?.x ?? 0
                y: win.box?.y ?? 0
                width: win.box?.w ?? 0
                height: win.box?.h ?? 0
                radius: win.box?.r ?? 0
                visible: win.box !== null
                color: "transparent"
                border.color: ui.line
                border.width: win.done ? 3 : 1.5
                Behavior on border.width {
                    NumberAnimation {
                        duration: 120
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Theme.curves.ease
                    }
                }
            }

            Tag {
                id: size
                readonly property var b: win.box
                visible: b !== null && !win.done
                text: b ? Math.round(b.w) + " × " + Math.round(b.h) : ""
                readonly property bool below: b ? b.y + b.h + 10 + 28 < ui.height - 8 : true
                x: b ? Math.max(8, b.x + b.w - width) : 0
                y: b ? (below ? b.y + b.h + 10 : b.y + b.h - 38) : 0
            }

            Slab {
                id: guide
                property bool short: false
                readonly property bool rec: win.mode === "rec"

                function fresh(): void {
                    short = false;
                    shorten.restart();
                }

                x: Math.min(win.px + 14, ui.width - width - 8)
                y: Math.min(win.py + 14, ui.height - 44)
                width: short ? 36 : gRow.implicitWidth + 18
                height: 36
                radius: 12
                clip: true
                opacity: win.drag || win.done ? 0 : 1

                Behavior on width {
                    NumberAnimation {
                        duration: 350
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Theme.curves.dec
                    }
                }

                Rectangle {
                    width: 12
                    height: 12
                    radius: 3
                    color: Theme.c.bg
                }

                Timer {
                    id: shorten
                    interval: 1000
                    onTriggered: guide.short = true
                }

                Row {
                    id: gRow
                    x: 9
                    height: 36

                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 18
                        name: guide.rec ? "videocam" : "content_cut"
                        size: 18
                    }

                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        leftPadding: 9
                        rightPadding: 4
                        size: 13
                        weight: 450
                        text: guide.rec ? "Record the region" : "Copy region"
                        opacity: guide.short ? 0 : 1
                        Behavior on opacity {
                            NumberAnimation {
                                duration: 200
                                easing.type: Easing.BezierSpline
                                easing.bezierCurve: Theme.curves.ease
                            }
                        }
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.CrossCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton

                onPressed: e => {
                    if (win.done)
                        return;
                    if (e.button === Qt.RightButton) {
                        ShellState.region = false;
                        return;
                    }
                    win.drag = {
                        x: e.x,
                        y: e.y,
                        moved: false
                    };
                }

                onPositionChanged: e => {
                    win.px = e.x;
                    win.py = e.y;
                    if (win.done)
                        return;
                    const d = win.drag;
                    if (!d) {
                        const t = win.hit(e.x, e.y);
                        if (t !== win.hover)
                            win.hover = t;
                        return;
                    }
                    if (!d.moved && Math.hypot(e.x - d.x, e.y - d.y) < 4)
                        return;
                    d.moved = true;
                    win.box = {
                        x: Math.min(d.x, e.x),
                        y: Math.min(d.y, e.y),
                        w: Math.abs(e.x - d.x),
                        h: Math.abs(e.y - d.y),
                        r: 0
                    };
                }

                onReleased: e => {
                    const d = win.drag;
                    win.drag = null;
                    if (!d || win.done)
                        return;
                    if (d.moved && win.box && win.box.w > 2 && win.box.h > 2)
                        win.commit(win.box);
                    else if (!d.moved && win.hover)
                        win.commit(win.hover);
                    else
                        win.box = null;
                }
            }
        }
    }
}
