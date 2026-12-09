import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.settings

ShellRoot {
    settings.watchFiles: false

    Settings {}

    IpcHandler {
        target: "settings"

        function raise(): void {
            Hyprland.dispatch("hl.dsp.focus({ window = \"title:^Settings$\" })");
        }
    }
}
