pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.common

Singleton {
    id: root

    readonly property bool active: proc.running
    property real since: 0
    property int secs: 0
    property string file: ""

    function path(dir: string, stem: string, ext: string): string {
        const d = dir.replace(/^~/, Quickshell.env("HOME")).replace(/\/$/, "");
        return d + "/" + stem + "_" + Qt.formatDateTime(new Date(), "yyyy-MM-dd_HH-mm-ss") + "." + ext;
    }

    function start(x: int, y: int, w: int, h: int): void {
        if (proc.running)
            return;
        file = path(Config.options.recPath || "~/Videos", "Recording", "mp4");
        proc.command = ["sh", "-c", "mkdir -p \"$(dirname \"$1\")\" && exec wf-recorder -y -g \"$2\" -f \"$1\"", "sh", file, x + "," + y + " " + w + "x" + h];
        since = Date.now();
        secs = 0;
        proc.running = true;
    }

    function stop(): void {
        if (proc.running)
            proc.signal(2);
    }

    Process {
        id: proc
        onExited: root.secs = 0
    }

    Timer {
        running: root.active
        interval: 1000
        repeat: true
        onTriggered: root.secs = Math.round((Date.now() - root.since) / 1000)
    }
}
