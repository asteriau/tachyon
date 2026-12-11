import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.common
import qs.core
import qs.services

PanelWindow {
    id: win

    property bool want: false
    property string source: "status"
    property real sheetWidth: 400
    property real fullH: 100
    property string name: "sheet"
    property bool centered: false
    property bool floating: false
    readonly property real gap: floating ? 10 : 0
    default property alias content: inner.data
    readonly property bool atTop: Config.options.barPos === "top"
    readonly property bool open: want && shown
    property bool shown: false
    property bool settled: false

    property real t: 0
    property real fade: 0
    property bool hazy: false
    property real aW: 60
    property real aH: 0
    property real aR: 6
    property real shownH: fullH
    property real shutW: 0
    property int growMs: 500
    property var growCurve: Theme.curves.spatial
    property int keys: WlrKeyboardFocus.OnDemand

    signal dismissed

    function shutWidth(): real {
        if (shutW > 0)
            return shutW;
        const bar = ShellState.bars.find(b => b.modelData === win.screen);
        const s = bar ? bar.span(win.source) : null;
        if (!s)
            return centered ? 140 : 60;
        return centered ? s.w : Math.max(24, bar.width - s.x - gap);
    }

    function docked(): bool {
        return !centered && ((name !== "sidebar" && ShellState.sidebar) || (name !== "calendar" && ShellState.calendar));
    }

    function begin(): void {
        if (!open)
            return;
        const h = ShellState.handoff;
        const near = !centered && h && !!h.floating === floating && h.name !== name && Date.now() - h.time < 150;
        hold.stop();
        holding = false;
        inAnim.stop();
        outAnim.stop();
        if (near) {
            aW = h.w;
            aH = h.h;
            aR = 16;
        } else {
            aW = shutWidth();
            aH = 0;
            aR = 6;
        }
        ShellState.handoff = null;
        t = 0;
        fade = 0;
        hazy = true;
        gate.frames = 0;
        gate.ticks = 0;
        gate.start();
    }

    FrameAnimation {
        id: gate
        property int frames: 0
        property int ticks: 0
        onTriggered: {
            if ((!win.backingWindowVisible && ++ticks < 30) || ++frames < 2)
                return;
            stop();
            ShellState.drawn = "";
            ShellState.drawn = win.name;
            if (win.open)
                inAnim.start();
        }
    }

    property bool holding: false

    function release(): void {
        hold.stop();
        if (!holding)
            return;
        holding = false;
        if (open)
            return;
        outAnim.stop();
        t = 0;
        fade = 0;
        aW = 0;
        aH = 0;
    }

    Timer {
        id: hold
        interval: 300
        onTriggered: win.release()
    }

    Connections {
        target: ShellState

        function onDrawnChanged(): void {
            if (win.holding && ShellState.drawn !== "" && ShellState.drawn !== win.name)
                win.release();
        }
    }

    function end(): void {
        gate.stop();
        inAnim.stop();
        if (!centered)
            ShellState.handoff = {
                name: name,
                floating: floating,
                w: sheet.width,
                h: sheet.height,
                time: Date.now()
            };
        Qt.callLater(() => {
            if (win.open)
                return;
            if (win.docked()) {
                win.holding = true;
                hold.restart();
                return;
            }
            win.aW = win.shutWidth();
            win.aH = 0;
            win.aR = 6;
            win.hazy = false;
            outAnim.start();
        });
    }

    screen: Screens.list.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Screens.list[0]
    anchors.right: !centered
    anchors.bottom: !atTop
    anchors.top: atTop
    margins.bottom: 38
    margins.top: 38
    exclusionMode: ExclusionMode.Ignore
    implicitWidth: sheetWidth + gap + (centered ? 2 : 1) * (16 + 24)
    implicitHeight: (screen?.height ?? 1080) - 38
    color: "transparent"
    visible: want || t > 0 || gate.running || inAnim.running || outAnim.running
    WlrLayershell.namespace: "tachyon-" + name
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: keys

    Component.onCompleted: shown = true
    onOpenChanged: {
        settled = false;
        if (open)
            Qt.callLater(begin);
        else
            end();
    }

    Behavior on shownH {
        enabled: win.settled
        NumberAnimation {
            duration: win.growMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: win.growCurve
        }
    }

    ParallelAnimation {
        id: inAnim
        NumberAnimation {
            target: win
            property: "t"
            to: 1
            duration: 400
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curves.dec
        }
        SequentialAnimation {
            PauseAnimation {
                duration: 110
            }
            NumberAnimation {
                target: win
                property: "fade"
                to: 1
                duration: 220
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curves.effects
            }
        }
        onFinished: {
            win.hazy = false;
            win.settled = true;
        }
    }

    ParallelAnimation {
        id: outAnim
        NumberAnimation {
            target: win
            property: "t"
            to: 0
            duration: 200
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curves.acc
        }
        NumberAnimation {
            target: win
            property: "fade"
            to: 0
            duration: 90
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curves.exit
        }
    }

    mask: Region {
        item: sheet
        Region {
            item: shoulder
        }
        Region {
            item: shoulder2
        }
    }

    HyprlandFocusGrab {
        active: win.open
        windows: [win].concat(ShellState.bars)
        onCleared: win.dismissed()
    }

    RectangularShadow {
        anchors.fill: sheet
        blur: 18
        color: Theme.light ? Qt.rgba(.08, .08, .08, .14) : Qt.rgba(.04, .04, .04, .45)
        topLeftRadius: sheet.topLeftRadius
        bottomLeftRadius: sheet.bottomLeftRadius
        topRightRadius: sheet.topRightRadius
        bottomRightRadius: sheet.bottomRightRadius
        visible: sheet.visible
    }

    Rectangle {
        id: sheet

        readonly property real r: win.aR + (16 - win.aR) * win.t

        x: win.centered ? (parent.width - width) / 2 : parent.width - width - win.gap
        y: win.atTop ? win.gap : parent.height - height - win.gap
        width: Math.max(0, win.aW + (win.sheetWidth - win.aW) * win.t)
        height: Math.max(0, win.aH + (win.shownH - win.aH) * win.t)
        visible: height > 0.5
        color: Theme.c.bg
        topLeftRadius: win.floating || !win.atTop ? r : 0
        bottomLeftRadius: win.floating || win.atTop ? r : 0
        topRightRadius: win.floating || (win.centered && !win.atTop) ? r : 0
        bottomRightRadius: win.floating || (win.centered && win.atTop) ? r : 0
        clip: true

        Item {
            id: inner
            x: win.centered ? (parent.width - width) / 2 : parent.width - width
            y: win.atTop ? 0 : parent.height - height
            width: win.sheetWidth
            height: win.fullH
            focus: true
            opacity: win.fade
            layer.enabled: win.hazy && win.fade < 1
            layer.effect: MultiEffect {
                blurEnabled: true
                blurMax: 12
                blur: 1 - win.fade
            }
        }
    }

    Shape {
        id: shoulder

        readonly property real s: sheet.r

        x: sheet.x - s
        y: win.atTop ? 0 : parent.height - s
        width: win.floating ? 0 : s
        height: s
        visible: !win.floating && sheet.visible
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: Theme.c.bg
            strokeColor: "transparent"
            startX: 0
            startY: win.atTop ? 0 : shoulder.s
            PathLine { x: shoulder.s; y: win.atTop ? 0 : shoulder.s }
            PathLine { x: shoulder.s; y: win.atTop ? shoulder.s : 0 }
            PathArc {
                x: 0
                y: win.atTop ? 0 : shoulder.s
                radiusX: shoulder.s
                radiusY: shoulder.s
                direction: win.atTop ? PathArc.Counterclockwise : PathArc.Clockwise
            }
        }
    }

    Shape {
        id: shoulder2

        readonly property real s: sheet.r

        x: sheet.x + sheet.width
        y: win.atTop ? 0 : parent.height - s
        width: win.floating ? 0 : s
        height: s
        visible: win.centered && !win.floating && sheet.visible
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: Theme.c.bg
            strokeColor: "transparent"
            startX: shoulder2.s
            startY: win.atTop ? 0 : shoulder2.s
            PathLine { x: 0; y: win.atTop ? 0 : shoulder2.s }
            PathLine { x: 0; y: win.atTop ? shoulder2.s : 0 }
            PathArc {
                x: shoulder2.s
                y: win.atTop ? 0 : shoulder2.s
                radiusX: shoulder2.s
                radiusY: shoulder2.s
                direction: win.atTop ? PathArc.Clockwise : PathArc.Counterclockwise
            }
        }
    }
}
