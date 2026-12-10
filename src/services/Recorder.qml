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

    function run(args: list<string>): void {
        if (proc.running)
            return;
        file = path(Config.options.recPath || "~/Videos", "Recording", "mp4");
        proc.command = ["sh", "-c", "mkdir -p \"$(dirname \"$1\")\" && f=$1 && shift && exec wf-recorder -y --pixel-format yuv420p \"$@\" -f \"$f\"", "sh", file].concat(args);
        since = Date.now();
        secs = 0;
        proc.running = true;
    }

    function start(x: int, y: int, w: int, h: int): void {
        run(["-g", x + "," + y + " " + w + "x" + h]);
    }

    function screen(output: string, sound: bool): void {
        if (!sound) {
            run(["-o", output]);
            return;
        }
        audio.output = output;
        audio.running = true;
    }

    function stop(): void {
        if (proc.running)
            proc.signal(2);
    }

    Process {
        id: proc
        onExited: root.secs = 0
    }

    Process {
        id: audio
        property string output: ""
        command: ["pactl", "get-default-sink"]
        stdout: StdioCollector {
            onStreamFinished: root.run(["-o", audio.output].concat(text.trim() ? ["--audio=" + text.trim() + ".monitor"] : []))
        }
    }

    Timer {
        running: root.active
        interval: 1000
        repeat: true
        onTriggered: root.secs = Math.round((Date.now() - root.since) / 1000)
    }
}
