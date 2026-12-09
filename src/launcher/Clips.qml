import QtQuick
import Quickshell
import Quickshell.Io
import "launcher.js" as L

Scope {
    id: root

    property var items: []
    readonly property string cache: (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/tachyon-clip"
    property var thumbs: ({})

    function refresh(): void {
        if (list.running)
            return;
        list.found = [];
        list.running = true;
    }

    function copy(id: string): void {
        Quickshell.execDetached(["sh", "-c", "cliphist decode \"$1\" | wl-copy", "sh", id]);
    }

    function thumb(id: string): string {
        if (thumbs[id] !== undefined)
            return thumbs[id];
        const t = Object.assign({}, thumbs);
        t[id] = "";
        thumbs = t;
        const file = cache + "/" + id;
        const p = decode.createObject(root, {
            command: ["sh", "-c", "mkdir -p \"$2\" && [ -s \"$3\" ] || cliphist decode \"$1\" > \"$3\"", "sh", id, cache, file]
        });
        p.exited.connect(code => {
            if (code === 0) {
                const n = Object.assign({}, root.thumbs);
                n[id] = "file://" + file;
                root.thumbs = n;
            }
            p.destroy();
        });
        p.running = true;
        return "";
    }

    Component {
        id: decode
        Process {}
    }

    Process {
        id: list

        property var found: []

        command: ["cliphist", "list"]
        stdout: SplitParser {
            onRead: line => {
                const c = L.clipLine(line);
                if (c)
                    list.found.push(c);
            }
        }
        onExited: root.items = list.found
    }
}
