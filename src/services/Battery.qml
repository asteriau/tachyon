pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.UPower
import qs.common
import "battery.js" as B

Singleton {
    readonly property var dev: UPower.displayDevice
    readonly property bool present: (dev?.isLaptopBattery ?? false) && dev.isPresent
    readonly property int level: Math.round((dev?.percentage ?? 0) * 100)
    readonly property bool charging: dev?.state === UPowerDeviceState.Charging || dev?.state === UPowerDeviceState.PendingCharge || dev?.state === UPowerDeviceState.FullyCharged
    readonly property bool low: !charging && level <= Config.options.batLow
    property var state: null

    function tell(title: string, body: string, urgency: string): void {
        Quickshell.execDetached(["notify-send", "-a", "Battery", "-u", urgency, title, body]);
    }

    function check(): void {
        if (!present)
            return;
        const r = B.next(state, level, charging, Config.options);
        state = r.state;
        if (r.action === "low")
            tell("Battery low", level + "% left. Plug in soon.", "normal");
        else if (r.action === "crit")
            tell("Battery critical", level + "% left. Plug in now.", "critical");
        else if (r.action === "full")
            tell("Battery charged", level + "%. You can unplug it now.", "normal");
        else if (r.action === "suspend")
            Session.sleep();
    }

    onLevelChanged: check()
    onChargingChanged: check()
    onPresentChanged: check()
}
