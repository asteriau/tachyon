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
        notify("Recording started", "Press the record key again to stop");
    }

    function withSound(args: list<string>): void {
        audio.args = args;
        audio.running = true;
    }

    function start(x: int, y: int, w: int, h: int): void {
        withSound(["-g", x + "," + y + " " + w + "x" + h]);
    }

    function screen(output: string): void {
        withSound(["-o", output]);
    }

    function notify(title: string, body: string): void {
        Quickshell.execDetached(["notify-send", "-a", "Recorder", title, body]);
    }

    function stop(): void {
        if (proc.running)
            proc.signal(2);
    }

    Process {
        id: proc
        onExited: {
            root.secs = 0;
            Quickshell.execDetached(["sh", "-c", "if [ -s \"$1\" ]; then notify-send -a Recorder \"Recording saved\" \"Saved to $2\"; else notify-send -a Recorder \"Recording failed\" \"Nothing was saved\"; fi", "sh", root.file, root.file.replace(Quickshell.env("HOME"), "~")]);
        }
    }

    Process {
        id: audio
        property list<string> args: []
        command: ["pactl", "get-default-sink"]
        stdout: StdioCollector {
            onStreamFinished: root.run(audio.args.concat(text.trim() ? ["--audio=" + text.trim() + ".monitor"] : []))
        }
    }

    Timer {
        running: root.active
        interval: 1000
        repeat: true
        onTriggered: root.secs = Math.round((Date.now() - root.since) / 1000)
    }
}
