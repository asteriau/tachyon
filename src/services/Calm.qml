pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland

Singleton {
    id: root

    function apply(): void {
        if (Hyprland.usingLua)
            Quickshell.execDetached(["hyprctl", "eval", "hl.layer_rule({ match = { namespace = \"^tachyon-.*\" }, no_anim = true })"]);
        else
            Quickshell.execDetached(["hyprctl", "keyword", "layerrule", "noanim, ^(tachyon-.*)$"]);
    }

    Component.onCompleted: apply()

    Connections {
        target: Hyprland
        function onRawEvent(e: HyprlandEvent): void {
            if (e.name === "configreloaded")
                root.apply();
        }
    }
}
