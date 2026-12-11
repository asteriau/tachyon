pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.common

Singleton {
    id: root

    property bool on: false
    property real until: 0
    property int minutes: 0

    function set(v: bool, mins: int): void {
        on = v;
        minutes = mins;
        until = v && mins > 0 ? Date.now() + mins * 60000 : 0;
        file.setText(JSON.stringify({ on: root.on, until: root.until, minutes: root.minutes }));
    }

    function restore(): void {
        let s;
        try {
            s = JSON.parse(file.text());
        } catch (e) {
            return;
        }
        if (!s.on || (s.until > 0 && s.until <= Date.now()))
            return;
        on = true;
        minutes = s.minutes || 0;
        until = s.until || 0;
    }

    FileView {
        id: file
        path: Paths.stateDir + "/awake.json"
        blockLoading: true
        atomicWrites: true
        printErrors: false
        onLoaded: root.restore()
    }

    Timer {
        running: root.on && root.until > 0
        interval: Math.max(1000, root.until - Date.now())
        onTriggered: root.set(false, 0)
    }

    Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", Paths.stateDir])
}
