pragma Singleton

import Quickshell
import Quickshell.Hyprland
import qs.common
import qs.core

Singleton {
    function lock(): void {
        ShellState.lock = true;
    }

    function logout(): void {
        Quickshell.execDetached(Hyprland.usingLua ? ["hyprctl", "dispatch", "hl.dsp.exit()"] : ["hyprctl", "dispatch", "exit"]);
    }

    function sleep(): void {
        Idle.dpms(true);
        Quickshell.execDetached(["sh", "-c", "sleep 1; systemctl suspend"]);
    }

    function hibernate(): void {
        Quickshell.execDetached(["systemctl", "hibernate"]);
    }

    function reboot(): void {
        Quickshell.execDetached(["systemctl", "reboot"]);
    }

    function firmware(): void {
        Quickshell.execDetached(["systemctl", "reboot", "--firmware-setup"]);
    }

    function poweroff(): void {
        Quickshell.execDetached(["systemctl", "poweroff"]);
    }

    function taskManager(): void {
        const own = Config.options.taskManager;
        const pick = "for a in missioncenter plasma-systemmonitor gnome-system-monitor; do command -v $a >/dev/null && exec $a; done; exec ${TERMINAL:-foot} -e btop";
        Quickshell.execDetached(["systemd-run", "--user", "--scope", "--quiet", "env", "-u", "FONTCONFIG_FILE", "-u", "TACHYON_SHARE", "-u", "TACHYON_BIN", "sh", "-c", own ? "exec " + own : pick]);
    }
}
