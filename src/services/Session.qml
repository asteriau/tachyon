pragma Singleton

import Quickshell
import Quickshell.Hyprland

Singleton {
    function lock(): void {
        Quickshell.execDetached(["loginctl", "lock-session"]);
    }

    function logout(): void {
        Quickshell.execDetached(Hyprland.usingLua ? ["hyprctl", "dispatch", "hl.dsp.exit()"] : ["hyprctl", "dispatch", "exit"]);
    }

    function reboot(): void {
        Quickshell.execDetached(["systemctl", "reboot"]);
    }

    function poweroff(): void {
        Quickshell.execDetached(["systemctl", "poweroff"]);
    }
}
