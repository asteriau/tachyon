import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.common

Scope {
    id: root

    function run(name: string): void {
        switch (name) {
        case "clipboard":
            ShellState.toggle("launcher");
            if (ShellState.launcher)
                ShellState.launcherQuery = Config.options.prefixes.clipboard;
            break;
        case "record":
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
        model: ["launcher", "clipboard", "sidebar", "session", "cheatsheet", "region", "record", "lock", "settings", "reload"]

        GlobalShortcut {
            required property string modelData
            appid: "tachyon"
            name: modelData
            onPressed: root.run(modelData)
        }
    }
}
