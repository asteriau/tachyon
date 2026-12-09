import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.common
import qs.services

Scope {
    id: root

    function run(name: string): void {
        switch (name) {
        case "clipboard":
            ShellState.launcherTab = "clip";
            ShellState.toggle("launcher");
            break;
        case "launcher":
            ShellState.launcherTab = "apps";
            ShellState.toggle("launcher");
            break;
        case "region":
            ShellState.regionMode = "copy";
            ShellState.toggle("region");
            break;
        case "record":
            if (Recorder.active) {
                Recorder.stop();
                break;
            }
            ShellState.regionMode = "rec";
            ShellState.toggle("region");
            break;
        case "settings":
            Quickshell.execDetached([Quickshell.env("TACHYON_BIN") || "tachyon", "settings"]);
            break;
        case "reload":
            Quickshell.reload(false);
            break;
        default:
            ShellState.toggle(name);
        }
    }

    Variants {
        model: ["launcher", "clipboard", "sidebar", "player", "session", "cheatsheet", "region", "record", "lock", "settings", "reload"]

        GlobalShortcut {
            required property string modelData
            appid: "tachyon"
            name: modelData
            onPressed: root.run(modelData)
        }
    }
}
