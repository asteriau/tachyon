import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import qs.common
import qs.widgets

Item {
    id: root

    required property var barWindow
    required property bool atTop
    property bool open: false
    readonly property int count: SystemTray.items.values.length

    visible: count > 0
    implicitWidth: 20
    implicitHeight: 38

    Shade {
        x: -3
        y: 4
        width: 26
        height: 30
        lit: hover.hovered || root.open
    }

    Icon {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -1
        name: "chevron_left"
        size: 20
        rotation: root.open ? (root.atTop ? -90 : 90) : 0
        Behavior on rotation {
            NumberAnimation {
                duration: 160
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curves.effects
            }
        }
    }

    HoverHandler {
        id: hover
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        onTapped: root.open = !root.open
    }

    LazyLoader {
        active: root.open

        TrayFlyout {
            anchorItem: root
            barWindow: root.barWindow
            atTop: root.atTop
            onDismissed: root.open = false
        }
    }
}
