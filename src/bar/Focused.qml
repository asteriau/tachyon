import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets
import qs.common
import qs.widgets

Item {
    id: root

    required property HyprlandMonitor monitor
    readonly property HyprlandToplevel win: Hyprland.activeToplevel
    readonly property bool ours: win !== null && win.monitor === monitor && win.workspace === monitor?.activeWorkspace
    readonly property string title: ours ? win.title : ""
    readonly property string app: ours ? win.wayland?.appId ?? "" : ""

    property var shown: ({ title: "", app: "" })
    property int face: 0

    function show(): void {
        if (title === shown.title && app === shown.app)
            return;
        const appChanged = app !== shown.app;
        shown = { title: title, app: app };
        if (!title) {
            a.opacity = 0;
            b.opacity = 0;
            iconA.opacity = 0;
            iconB.opacity = 0;
            return;
        }
        face = 1 - face;
        const next = face ? b : a, prev = face ? a : b;
        next.text = title;
        next.opacity = 1;
        prev.opacity = 0;
        if (appChanged) {
            const entry = DesktopEntries.heuristicLookup(app);
            const src = Quickshell.iconPath(entry?.icon ?? app, true);
            const ni = face ? iconB : iconA, pi = face ? iconA : iconB;
            ni.source = src;
            ni.opacity = 1;
            pi.opacity = 0;
        }
    }

    onTitleChanged: show()
    onAppChanged: show()
    Component.onCompleted: show()

    readonly property real textWidth: Math.min(300, (face ? b : a).implicitWidth)
    implicitWidth: shown.title ? 26 + textWidth : 0
    implicitHeight: 38
    clip: true

    Behavior on implicitWidth {
        NumberAnimation {
            duration: 300
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curves.dec
        }
    }

    component Fading: NumberAnimation {
        duration: 200
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.curves.effects
    }

    IconImage {
        id: iconA
        y: 10
        implicitSize: 18
        opacity: 0
        Behavior on opacity { Fading {} }
    }

    IconImage {
        id: iconB
        y: 10
        implicitSize: 18
        opacity: 0
        Behavior on opacity { Fading {} }
    }

    Label {
        id: a
        x: 26
        height: 38
        opacity: 0
        Behavior on opacity { Fading {} }
    }

    Label {
        id: b
        x: 26
        height: 38
        opacity: 0
        Behavior on opacity { Fading {} }
    }

    FadeEnd {
        x: root.width - width
        height: 38
        base: Theme.c.bg
        visible: (root.face ? b : a).implicitWidth > 301
    }
}
