pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.common

Singleton {
    id: root

    property bool on: false
    readonly property int temperature: Math.round(6500 - Config.options.nightWarmth * 40)

    Process {
        running: root.on
        command: ["hyprsunset", "-t", String(root.temperature)]
    }
}
