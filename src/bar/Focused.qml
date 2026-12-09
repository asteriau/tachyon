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
        grow.stop();
        shrink.stop();
        if (!title) {
            for (const it of [a, b, iconA, iconB]) {
                it.dur = 220;
                it.opacity = 0;
            }
            shrink.start();
            return;
        }
        face = 1 - face;
        const next = face ? b : a, prev = face ? a : b;
        next.text = title;
        next.dur = 200;
        prev.dur = 160;
        next.opacity = 1;
        prev.opacity = 0;
        if (appChanged) {
            const entry = DesktopEntries.heuristicLookup(app);
            const src = Quickshell.iconPath(entry?.icon ?? app, true);
            const ni = face ? iconB : iconA, pi = face ? iconA : iconB;
            ni.source = src;
            ni.dur = 200;
            pi.dur = 160;
            ni.opacity = 1;
            pi.opacity = 0;
        }
        growW.to = 26 + Math.min(300, next.implicitWidth);
        grow.start();
    }

    property real boxW: 0

    ParallelAnimation {
        id: grow
        NumberAnimation {
            id: growW
            target: root
            property: "boxW"
            duration: 400
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curves.dec
        }
        NumberAnimation {
            target: root
            property: "opacity"
            to: 1
            duration: 400
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curves.dec
        }
    }

    SequentialAnimation {
        id: shrink
        PauseAnimation {
            duration: 80
        }
        ParallelAnimation {
            NumberAnimation {
                target: root
                property: "boxW"
                to: 0
                duration: 450
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [.4, 0, .2, 1, 1, 1]
            }
            NumberAnimation {
                target: root
                property: "opacity"
                to: 0
                duration: 450
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [.4, 0, .2, 1, 1, 1]
            }
        }
    }

    onTitleChanged: show()
    onAppChanged: show()
    Component.onCompleted: show()

    implicitWidth: boxW
    opacity: 0
    implicitHeight: 38
    clip: true

    component Fading: NumberAnimation {
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.curves.effects
    }

    Ink {
        target: iconA
    }

    IconImage {
        id: iconA
        property int dur: 200
        y: 10
        implicitSize: 18
        opacity: 0
        Behavior on opacity { Fading { duration: iconA.dur } }
    }

    Ink {
        target: iconB
    }

    IconImage {
        id: iconB
        property int dur: 200
        y: 10
        implicitSize: 18
        opacity: 0
        Behavior on opacity { Fading { duration: iconB.dur } }
    }

    Ink {
        target: a
    }

    Label {
        id: a
        property int dur: 200
        x: 26
        height: 38
        weight: 450
        opacity: 0
        Behavior on opacity { Fading { duration: a.dur } }
    }

    Ink {
        target: b
    }

    Label {
        id: b
        property int dur: 200
        x: 26
        height: 38
        weight: 450
        opacity: 0
        Behavior on opacity { Fading { duration: b.dur } }
    }

    FadeEnd {
        x: root.width - width
        height: 38
        base: Theme.c.bg
        visible: (root.face ? b : a).implicitWidth > 301
    }
}
