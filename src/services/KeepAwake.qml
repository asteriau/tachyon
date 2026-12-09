pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    property bool on: false
    property real until: 0
    property int minutes: 0

    function set(v: bool, mins: int): void {
        on = v;
        minutes = mins;
        until = v && mins > 0 ? Date.now() + mins * 60000 : 0;
    }

    Timer {
        running: root.on && root.until > 0
        interval: Math.max(1000, root.until - Date.now())
        onTriggered: root.set(false, 0)
    }
}
