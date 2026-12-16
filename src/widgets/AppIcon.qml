import QtQuick
import Quickshell.Widgets

// An app or tray icon with the same soft shadow as text.
IconImage {
    id: root

    IconImage {
        id: twin
        anchors.fill: parent
        visible: false
        source: root.source
        implicitSize: root.implicitSize
    }

    Cast {
        source: twin
        z: -1
        size: Math.min(root.width, root.height)
    }
}
