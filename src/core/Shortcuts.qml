import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.common
import qs.services

Scope {
    id: root

    property bool superHeld: false
    property bool superArmed: false

    function interrupt(): void {
        if (superHeld)
            superArmed = false;
    }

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
        case "record-screen":
            if (Recorder.active)
                Recorder.stop();
            else
                Recorder.screen(Hyprland.focusedMonitor?.name ?? "");
            break;
        case "screenshot":
        case "screenshot-save":
            Shot.screen(Hyprland.focusedMonitor?.name ?? "", name === "screenshot-save");
            break;
        case "emoji":
            ShellState.launcherTab = "apps";
            ShellState.launcherQuery = Config.options.prefixes?.emoji ?? ":";
            ShellState.toggle("launcher");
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
        model: ["launcher", "clipboard", "sidebar", "player", "session", "cheatsheet", "region", "record", "record-screen", "screenshot", "screenshot-save", "emoji", "lock", "settings", "reload"]

        GlobalShortcut {
            required property string modelData
            appid: "tachyon"
            name: modelData
            onPressed: root.run(modelData)
        }
    }

    GlobalShortcut {
        appid: "tachyon"
        name: "super"
        onPressed: {
            root.superHeld = true;
            root.superArmed = true;
        }
        onReleased: {
            const go = root.superHeld && root.superArmed;
            root.superHeld = false;
            root.superArmed = false;
            if (go)
                root.run("launcher");
        }
    }

    Connections {
        target: Hyprland

        function onRawEvent(event: HyprlandEvent): void {
            if (!event.name.endsWith("layer"))
                root.interrupt();
        }
    }

    Connections {
        target: ShellState

        function onSidebarChanged(): void {
            root.interrupt();
        }
        function onSessionChanged(): void {
            root.interrupt();
        }
        function onCheatsheetChanged(): void {
            root.interrupt();
        }
        function onRegionChanged(): void {
            root.interrupt();
        }
        function onPlayerChanged(): void {
            root.interrupt();
        }
        function onLauncherChanged(): void {
            root.interrupt();
        }
        function onLockChanged(): void {
            root.interrupt();
        }
    }
}
