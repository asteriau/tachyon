pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.common
import "night.js" as N

Singleton {
    id: root

    property bool on: false
    property bool was: false
    readonly property int temperature: Math.round(6500 - Config.options.nightWarmth * 40)

    function window(): var {
        const o = Config.options;
        if (!o.nightAuto)
            return { from: o.nightFrom, to: o.nightTo };
        const s = N.sun(new Date(), 45);
        return { from: s.set, to: s.rise };
    }

    function tick(force: bool): void {
        const w = window();
        const now = N.inside(new Date(), w.from, w.to);
        if (force || now !== was)
            on = now;
        was = now;
    }

    Component.onCompleted: tick(true)

    Connections {
        target: Config
        function onChanged(key: string) {
            if (["nightAuto", "nightFrom", "nightTo"].indexOf(key) !== -1)
                root.tick(true);
        }
    }

    Timer {
        running: true
        repeat: true
        interval: 60000
        onTriggered: root.tick(false)
    }

    Process {
        id: sunset
        running: root.on
        command: ["hyprsunset", "-t", String(root.temperature)]
    }

    onTemperatureChanged: if (sunset.running)
        push.restart()

    Timer {
        id: push
        interval: 40
        onTriggered: Quickshell.execDetached(["hyprctl", "hyprsunset", "temperature", String(root.temperature)])
    }
}
