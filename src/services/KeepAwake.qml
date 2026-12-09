pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    property bool on: false
    property real until: 0

    function set(v: bool, minutes: int): void {
        on = v;
        until = v && minutes > 0 ? Date.now() + minutes * 60000 : 0;
    }

    Timer {
        running: root.on && root.until > 0
        interval: Math.max(1000, root.until - Date.now())
        onTriggered: root.set(false, 0)
    }
}
