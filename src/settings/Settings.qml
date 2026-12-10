import QtQuick
import Quickshell

FloatingWindow {
    title: "Settings"
    implicitWidth: 1100
    implicitHeight: 750
    color: Look.c.bg
    onClosed: Qt.quit()

    SettingsView {
        anchors.fill: parent
    }
}
