import QtQuick
import Quickshell
import Quickshell.Io
import qs.common

Scope {
    id: root

    required property var shortcuts

    IpcHandler {
        target: "shell"

        function ping(): string {
            return "pong";
        }

        function toggle(name: string): string {
            return ShellState.toggle(name) ? "ok" : "unknown: " + name;
        }

        function open(name: string): string {
            return name === "lock" || ShellState.popups.indexOf(name) !== -1 ? String(ShellState[name]) : "unknown: " + name;
        }

        function press(name: string): string {
            root.shortcuts.run(name);
            return "ok";
        }

        function reload(): string {
            Quickshell.reload(false);
            return "ok";
        }

        function get(key: string): string {
            return JSON.stringify(Config.options[key]);
        }
    }

    IpcHandler {
        target: "config"

        function set(key: string, value: string): string {
            let v;
            try {
                v = JSON.parse(value);
            } catch (e) {
                v = value;
            }
            Config.set(key, v);
            return JSON.stringify(Config.options[key]);
        }
    }

    IpcHandler {
        target: "launcher"

        function search(query: string): string {
            ShellState.launcherTab = "apps";
            ShellState.launcherQuery = query;
            if (!ShellState.launcher)
                ShellState.toggle("launcher");
            return "ok";
        }

        function clipboard(query: string): string {
            ShellState.launcherTab = "clip";
            ShellState.launcherQuery = query;
            if (!ShellState.launcher)
                ShellState.toggle("launcher");
            return "ok";
        }
    }

    IpcHandler {
        target: "cheatsheet"

        function search(query: string): string {
            ShellState.cheatQuery = query;
            if (!ShellState.cheatsheet)
                ShellState.toggle("cheatsheet");
            return "ok";
        }
    }
}
