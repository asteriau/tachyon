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
    property real from: 60
    property real sheetWidth: 400
    property real fullH: 100
    property string name: "sheet"
    property bool centered: false
    default property alias content: inner.data
    readonly property bool atTop: Config.options.barPos === "top"
    readonly property bool open: want && shown
    property bool shown: false
    property bool settled: false

    signal dismissed

    screen: Screens.list.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Screens.list[0]
    anchors.right: !centered
    anchors.bottom: !atTop
    anchors.top: atTop
    margins.bottom: 38
    margins.top: 38
    exclusionMode: ExclusionMode.Ignore
    implicitWidth: sheetWidth + (centered ? 2 : 1) * (16 + 24)
    implicitHeight: (screen?.height ?? 1080) - 38
    color: "transparent"
    WlrLayershell.namespace: "tachyon-" + name
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    Component.onCompleted: shown = true
    onOpenChanged: {
        settled = false;
        if (open)
            settle.restart();
    }

    Timer {
        id: settle
        interval: 420
        onTriggered: win.settled = true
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
        opacity: sheet.height > 2 ? 1 : 0
    }

    Rectangle {
        id: sheet

        readonly property real r: 6 + 10 * Math.min(1, height / Math.max(1, win.fullH))

        x: win.centered ? (parent.width - width) / 2 : parent.width - width
        y: win.atTop ? 0 : parent.height - height
        width: win.open ? win.sheetWidth : win.from
        height: win.open ? win.fullH : 0
        color: Theme.c.bg
        topLeftRadius: win.atTop ? 0 : r
        bottomLeftRadius: win.atTop ? r : 0
        topRightRadius: win.centered && !win.atTop ? r : 0
        bottomRightRadius: win.centered && win.atTop ? r : 0
        clip: true

        Behavior on width { NumberAnimation { duration: win.open ? 400 : 200; easing.type: Easing.BezierSpline; easing.bezierCurve: win.open ? Theme.curves.dec : Theme.curves.acc } }
        Behavior on height { NumberAnimation { duration: !win.open ? 200 : win.settled ? 500 : 400; easing.type: Easing.BezierSpline; easing.bezierCurve: !win.open ? Theme.curves.acc : win.settled ? Theme.curves.spatial : Theme.curves.dec } }

        Item {
            id: inner
            x: win.centered ? (parent.width - width) / 2 : parent.width - width
            y: win.atTop ? 0 : parent.height - height
            width: win.sheetWidth
            height: win.fullH
            focus: true
        }
    }

    Shape {
        id: shoulder

        readonly property real s: sheet.r

        x: sheet.x - s
        y: win.atTop ? 0 : parent.height - s
        width: s
        height: s
        visible: sheet.height > 0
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
        width: s
        height: s
        visible: win.centered && sheet.height > 0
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
