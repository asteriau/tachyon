pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.common
import qs.core

Singleton {
    id: root

    readonly property bool armed: !KeepAwake.on

    function dpms(on: bool): void {
        const a = on ? "enable" : "disable";
        Hyprland.dispatch(Hyprland.usingLua ? "hl.dsp.dpms({ action = \"" + a + "\" })" : "dpms " + (on ? "on" : "off"));
    }

    IdleMonitor {
        enabled: root.armed && Config.options.idleLock > 0
        timeout: Config.options.idleLock * 60
        onIsIdleChanged: if (isIdle) ShellState.lock = true
    }

    Connections {
        target: Quickshell
        function onScreensChanged() {
            wake.restart();
        }
    }

    Timer {
        id: wake
        interval: 1000
        onTriggered: if (!off.isIdle) root.dpms(true)
    }

    IdleMonitor {
        id: off
        enabled: root.armed && Config.options.idleOff > 0
        timeout: Config.options.idleOff * 60
        onIsIdleChanged: root.dpms(!isIdle)
    }

    IdleMonitor {
        enabled: root.armed && Config.options.idleSuspend > 0
        timeout: Config.options.idleSuspend * 60
        onIsIdleChanged: if (isIdle) Session.sleep()
    }
}
