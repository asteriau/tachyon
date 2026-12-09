import QtQuick
import Quickshell
import qs.common
import qs.widgets

PopupWindow {
    id: root

    required property var parentWindow
    required property var handle
    required property real atX
    required property bool atTop
    property var stack: [handle]

    signal done

    anchor.window: parentWindow
    anchor.rect.x: atX
    anchor.rect.y: atTop ? parentWindow.height - 18 : -height + 18
    implicitWidth: Math.max(168, list.implicitWidth) + 8 + 56
    implicitHeight: list.implicitHeight + 8 + 56
    color: "transparent"
    visible: true

    QsMenuOpener {
        id: opener
        menu: root.stack[root.stack.length - 1]
    }

    Panel {
        x: 28
        y: 28
        width: root.width - 56
        height: list.implicitHeight + 8
        color: Theme.light ? "#f2eeee" : Theme.c.p3
        blur: 28
        shadow: Theme.light ? Qt.rgba(.04, .04, .04, .18) : Qt.rgba(.04, .04, .04, .55)

        Column {
            id: list
            x: 4
            y: 4
            width: parent.width - 8

            MenuRow {
                visible: root.stack.length > 1
                width: parent.width
                glyph: "chevron_left"
                label: "Back"
                onPicked: root.stack = root.stack.slice(0, -1)
            }

            Repeater {
                model: opener.children

                Loader {
                    id: slot

                    required property QsMenuEntry modelData

                    width: list.width
                    sourceComponent: modelData.isSeparator ? sep : row

                    Component {
                        id: sep

                        Item {
                            height: 9

                            Rectangle {
                                x: 10
                                y: 4
                                width: parent.width - 20
                                height: 1
                                color: Theme.c.hair
                            }
                        }
                    }

                    Component {
                        id: row

                        MenuRow {
                            readonly property QsMenuEntry e: slot.modelData
                            enabled: e.enabled
                            label: e.text.replace(/_(?!_)/g, "")
                            image: e.icon
                            checked: e.buttonType !== QsMenuButtonType.None && e.checkState === Qt.Checked
                            more: e.hasChildren
                            onPicked: {
                                if (e.hasChildren) {
                                    root.stack = root.stack.concat([e]);
                                    return;
                                }
                                e.triggered();
                                root.done();
                            }
                        }
                    }
                }
            }
        }
    }
}
