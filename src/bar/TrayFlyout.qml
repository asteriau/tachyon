import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import qs.common
import qs.widgets

PopupWindow {
    id: root

    required property Item anchorItem
    required property var barWindow
    required property bool atTop
    readonly property int cols: Math.min(4, Math.max(1, SystemTray.items.values.length))
    property var menuFor: null
    property bool leaving: false

    signal dismissed
    signal gone

    function leave(): void {
        if (leaving)
            return;
        leaving = true;
        rise.stop();
        fall.start();
        if (menu.item)
            menu.item.leave();
    }

    anchor.window: barWindow
    anchor.rect.x: barWindow.contentItem.mapFromItem(anchorItem, anchorItem.width / 2, 0).x - width / 2
    anchor.rect.y: atTop ? barWindow.barTop + 38 + 8 - 18 : barWindow.barTop - height + 18 - 8
    implicitWidth: grid.implicitWidth + 12 + 36
    implicitHeight: grid.implicitHeight + 12 + 36
    color: "transparent"
    visible: true

    HyprlandFocusGrab {
        active: true
        windows: menu.item ? [root, menu.item] : [root]
        onCleared: root.dismissed()
    }

    Panel {
        id: panel

        property real dy: root.atTop ? -8 : 8

        x: 18
        y: 18 + dy
        opacity: 0
        Component.onCompleted: rise.start()

        ParallelAnimation {
            id: rise
            NumberAnimation { target: panel; property: "opacity"; to: 1; duration: 220; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.ease }
            NumberAnimation { target: panel; property: "dy"; to: 0; duration: 220; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.ease }
        }

        ParallelAnimation {
            id: fall
            NumberAnimation { target: panel; property: "opacity"; to: 0; duration: 120; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.exit }
            NumberAnimation { target: panel; property: "dy"; to: root.atTop ? -8 : 8; duration: 120; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.exit }
            onFinished: root.gone()
        }
        width: grid.implicitWidth + 12
        height: grid.implicitHeight + 12
        radius: 10

        Item {
            focus: true
            Keys.onEscapePressed: root.dismissed()
        }

        Grid {
            id: grid
            x: 6
            y: 6
            columns: root.cols
            spacing: 2

            Repeater {
                model: SystemTray.items

                Item {
                    id: cell

                    required property SystemTrayItem modelData

                    width: 36
                    height: 36

                    Rectangle {
                        anchors.fill: parent
                        radius: 7
                        color: Theme.c.p3
                        opacity: tapHover.hovered ? 1 : 0
                    }

                    IconImage {
                        anchors.centerIn: parent
                        implicitSize: 18
                        source: cell.modelData.icon
                    }

                    HoverHandler {
                        id: tapHover
                        cursorShape: Qt.PointingHandCursor
                    }

                    TapHandler {
                        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                        onTapped: (point, button) => {
                            const it = cell.modelData;
                            if (button === Qt.RightButton || button === Qt.LeftButton && it.onlyMenu) {
                                if (root.menuFor && root.menuFor.item === it && menu.item)
                                    menu.item.leave();
                                else if (it.hasMenu) {
                                    const next = { item: it, x: cell.mapToItem(root.contentItem, 0, 0).x };
                                    if (menu.item && menu.item.leaving) {
                                        root.menuFor = null;
                                        Qt.callLater(() => root.menuFor = next);
                                    } else {
                                        root.menuFor = next;
                                    }
                                }
                                return;
                            }
                            if (button === Qt.MiddleButton)
                                it.secondaryActivate();
                            else
                                it.activate();
                            root.dismissed();
                        }
                    }
                }
            }
        }
    }

    LazyLoader {
        id: menu
        active: root.menuFor !== null

        TrayMenu {
            parentWindow: root
            handle: root.menuFor.item.menu
            atX: root.menuFor.x
            atTop: root.atTop
            onDone: root.dismissed()
            onGone: root.menuFor = null
        }
    }
}
