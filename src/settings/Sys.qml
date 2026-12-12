pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "pages.js" as P

Singleton {
    id: root

    property string distro: ""
    property string host: ""
    property string kernel: ""
    property string wm: "Hyprland"
    property real up: 0

    function value(src: string): string {
        return ({
                distro: distro,
                host: host,
                wm: wm,
                kernel: kernel,
                up: P.uptime(up)
            })[src] ?? "";
    }

    FileView {
        path: "/etc/os-release"
        onLoaded: root.distro = P.distro(text())
    }

    FileView {
        path: "/proc/sys/kernel/hostname"
        onLoaded: root.host = text().trim()
    }

    FileView {
        path: "/proc/sys/kernel/osrelease"
        onLoaded: root.kernel = text().trim()
    }

    FileView {
        id: upFile
        path: "/proc/uptime"
        onLoaded: root.up = Number(text().split(" ")[0])
    }

    Timer {
        interval: 60000
        running: true
        repeat: true
        onTriggered: upFile.reload()
    }

    Process {
        running: true
        command: ["hyprctl", "version", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const v = JSON.parse(text).version;
                    if (v)
                        root.wm = "Hyprland " + v;
                } catch (e) {}
            }
        }
    }
}
