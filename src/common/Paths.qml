pragma Singleton

import Quickshell

Singleton {
    readonly property string home: Quickshell.env("HOME")

    function xdg(name: string, fallback: string): string {
        const v = Quickshell.env(name);
        return v ? v : home + "/" + fallback;
    }

    readonly property string configDir: xdg("XDG_CONFIG_HOME", ".config") + "/tachyon"
    readonly property string configFile: configDir + "/shell.json"
    readonly property string stateDir: xdg("XDG_STATE_HOME", ".local/state") + "/tachyon-shell"
}
