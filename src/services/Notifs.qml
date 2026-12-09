pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs.common
import qs.core
import "../notif/notif.js" as N

Singleton {
    id: root

    property var list: []
    property bool dnd: false
    property bool seen: true
    property real now: Date.now()
    property var clearing: []
    property var doomed: []
    readonly property var groups: N.group(list)
    readonly property var popups: N.group(list.filter(e => e.popup))
    readonly property bool unread: list.length > 0 && !seen

    function entry(id: int): var {
        return list.find(e => e.id === id);
    }

    function drop(id: int): void {
        list = list.filter(e => e.id !== id);
    }

    function dismiss(id: int): void {
        const e = entry(id);
        drop(id);
        if (!e?.n)
            return;
        doomed = doomed.concat([e.n]);
        reap.restart();
    }

    function dismissApp(app: string): void {
        list.filter(e => e.app === app).forEach(e => dismiss(e.id));
    }

    function clear(): void {
        clearing = groups.map(g => g.app);
        clearNext();
    }

    function clearNext(): void {
        const app = clearing[0];
        clearing = clearing.slice(1);
        if (app !== undefined)
            dismissApp(app);
    }

    function unpop(app: string): void {
        list = list.map(e => e.app === app && (e.popup || e.held) ? Object.assign({}, e, { popup: false, held: false }) : e);
    }

    function hold(app: string, on: bool): void {
        if (!on && !ShellState.sidebar) {
            unpop(app);
            return;
        }
        list = list.map(e => e.app === app ? Object.assign({}, e, { held: on }) : e);
    }

    function add(n: Notification): void {
        n.tracked = true;
        const critical = n.urgency === NotificationUrgency.Critical;
        const popup = !ShellState.sidebar && (!dnd || critical);
        const e = {
            id: n.id,
            n: n,
            app: n.appName || "Notification",
            time: Date.now(),
            popup: popup,
            critical: critical,
            held: false,
            until: critical ? Infinity : Date.now() + Config.options.notifTimeout * 1000
        };
        list = list.filter(x => x.id !== n.id).concat([e]);
        seen = ShellState.sidebar;
        n.closed.connect(() => root.drop(e.id));
    }

    Connections {
        target: ShellState
        function onSidebarChanged() {
            if (!ShellState.sidebar)
                return;
            root.seen = true;
        }
    }

    Timer {
        running: root.clearing.length > 0
        interval: 60
        repeat: true
        onTriggered: root.clearNext()
    }

    Timer {
        id: reap
        interval: 440
        onTriggered: {
            const d = root.doomed;
            root.doomed = [];
            d.forEach(n => n?.dismiss());
        }
    }

    Timer {
        running: root.list.some(e => e.popup && !e.held)
        interval: 250
        repeat: true
        onTriggered: {
            const t = Date.now();
            if (root.list.some(e => e.popup && !e.held && e.until <= t))
                root.list = root.list.map(e => e.popup && !e.held && e.until <= t ? Object.assign({}, e, { popup: false }) : e);
        }
    }

    Timer {
        running: root.list.length > 0
        interval: 30000
        repeat: true
        triggeredOnStart: true
        onTriggered: root.now = Date.now()
    }

    NotificationServer {
        keepOnReload: false
        persistenceSupported: true
        bodySupported: true
        bodyMarkupSupported: false
        actionsSupported: true
        imageSupported: true
        onNotification: n => root.add(n)
    }
}
