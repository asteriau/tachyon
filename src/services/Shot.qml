pragma Singleton

import QtQuick
import Quickshell
import qs.common

Singleton {
    function take(args: list<string>, save: bool): void {
        const dir = save ? Config.options.shotPath || "~/Pictures/Screenshots" : Config.options.shotPath;
        const tmp = (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/tachyon";
        const file = Recorder.path(dir || tmp, dir ? "Screenshot" : "shot", "png");
        const title = dir ? "Screenshot saved" : "Screenshot copied";
        const body = dir ? "Saved to " + file.replace(Quickshell.env("HOME"), "~") : "Copied to the clipboard";
        const script = "f=$1; t=$2; b=$3; d=$4; shift 4; mkdir -p \"$(dirname \"$f\")\" \"$d\"; find \"$d\" -name 'shot_*.png' ! -path \"$f\" -delete; grim \"$@\" \"$f\" && wl-copy -t image/png < \"$f\" && notify-send -a Screenshot -h \"string:image-path:file://$f\" \"$t\" \"$b\"";
        Quickshell.execDetached(["sh", "-c", script, "sh", file, title, body, tmp].concat(args));
    }

    function region(x: int, y: int, w: int, h: int): void {
        take(["-g", x + "," + y + " " + w + "x" + h], false);
    }

    function screen(output: string, save: bool): void {
        take(["-o", output], save);
    }
}
