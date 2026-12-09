pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property string method: ""
    property bool probed: false
    property real value: 0
    property real wanted: -1

    function step(delta: real): void {
        if (!probed) {
            probe.running = true;
            pending = delta;
            return;
        }
        if (!method)
            return;
        wanted = Math.max(0.01, Math.min(1, (wanted < 0 ? value : wanted) + delta));
        value = wanted;
        if (!write.running)
            flush();
    }

    property real pending: 0

    function flush(): void {
        if (wanted < 0)
            return;
        const pct = Math.round(wanted * 100);
        wanted = -1;
        write.command = method === "backlight" ? ["brightnessctl", "-q", "-c", "backlight", "set", pct + "%"] : ["ddcutil", "--noverify", "--sleep-multiplier", ".1", "setvcp", "10", String(pct)];
        write.running = true;
    }

    Process {
        id: probe
        command: ["sh", "-c", "if brightnessctl -m -c backlight info 2>/dev/null; then :; else ddcutil getvcp 10 --brief 2>/dev/null | sed 's/^/ddc /'; fi"]
        stdout: StdioCollector {
            onStreamFinished: {
                const t = text.trim();
                if (t.startsWith("ddc ")) {
                    const p = t.split(/\s+/);
                    root.method = "ddc";
                    root.value = Number(p[4]) / Number(p[5]);
                } else if (t) {
                    root.method = "backlight";
                    root.value = parseInt(t.split(",")[3]) / 100;
                }
                root.probed = true;
                if (root.pending) {
                    const d = root.pending;
                    root.pending = 0;
                    root.step(d);
                }
            }
        }
    }

    Process {
        id: write
        onExited: root.flush()
    }
}
