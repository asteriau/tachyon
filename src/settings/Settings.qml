import QtQuick
import Quickshell

FloatingWindow {
    title: "Settings"
    implicitWidth: 1100
    implicitHeight: 750
    color: Look.c.bg

    SettingsView {
        anchors.fill: parent
    }
}
