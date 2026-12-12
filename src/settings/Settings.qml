import QtQuick
import Quickshell

FloatingWindow {
    title: "Settings"
    implicitWidth: 840
    implicitHeight: 640
    color: Look.c.bg
    onClosed: Qt.quit()

    SettingsView {
        anchors.fill: parent
    }
}
