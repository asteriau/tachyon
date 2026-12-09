import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import qs.common
import qs.widgets
import "pages.js" as P

Item {
    id: root

    property string distro: ""
    property string host: ""
    property string kernel: ""
    property real up: 0
    readonly property var facts: [["Distro", distro], ["Host", host], ["WM", "Hyprland"], ["Kernel", kernel], ["Up for", P.uptime(up)]]

    width: parent?.width ?? 640
    height: Math.max(590, col.height)

    FileView {
        path: "/etc/os-release"
        onLoaded: root.distro = P.distro(text())
    }

    FileView {
        path: "/proc/sys/kernel/hostname"
        onLoaded: root.host = text().trim()
    }

    FileView {
        path: "/proc/sys/kernel/osrelease"
        onLoaded: root.kernel = text().trim()
    }

    FileView {
        id: upFile
        path: "/proc/uptime"
        onLoaded: root.up = Number(text().split(" ")[0])
    }

    Timer {
        interval: 60000
        running: true
        repeat: true
        onTriggered: upFile.reload()
    }

    Column {
        id: col
        anchors.centerIn: parent
        width: 320

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            textFormat: Text.StyledText
            text: "(\\ /)<br>( <b>. .</b>)<br>c(<font color=\"" + Theme.c.red + "\">\"</font>)(<font color=\"" + Theme.c.red + "\">\"</font>)"
            color: Look.c.fg
            font.family: Theme.fontMono
            font.pixelSize: 36
            lineHeightMode: Text.FixedHeight
            lineHeight: 41.4
            renderType: Text.NativeRendering
        }

        Item {
            width: 1
            height: 24
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "tachyon"
            color: Look.c.fg
            font.family: Theme.fontMono
            font.pixelSize: 30
            font.weight: 500
            font.letterSpacing: -0.3
            lineHeightMode: Text.FixedHeight
            lineHeight: 30
            renderType: Text.NativeRendering
        }

        Item {
            width: 1
            height: 10
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "A shell that's slightly fast."
            color: Look.c.fg3
            font.family: Theme.fontMono
            font.pixelSize: 12
            lineHeightMode: Text.FixedHeight
            lineHeight: 15.6
            renderType: Text.NativeRendering
        }

        Item {
            width: 1
            height: 28
        }

        Repeater {
            model: root.facts

            Item {
                id: fact
                required property var modelData
                required property int index
                width: 320
                height: 37

                Rectangle {
                    visible: fact.index > 0
                    width: parent.width
                    height: 1
                    color: Look.c.hair
                }

                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    size: 14
                    color: Look.c.fg3
                    text: fact.modelData[0]
                }

                Label {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    size: 14
                    text: fact.modelData[1]
                }
            }
        }

        Item {
            width: 1
            height: 28
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 10

            LinkButton {
                text: "Source code"
                url: "https://github.com/asteriau/tachyon"

                Shape {
                    width: 17
                    height: 17
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        scale: Qt.size(17 / 16, 17 / 16)
                        strokeWidth: -1
                        fillColor: Look.c.fg
                        PathSvg {
                            path: "M8 0C3.58 0 0 3.58 0 8c0 3.54 2.29 6.53 5.47 7.59.4.07.55-.17.55-.38 0-.19-.01-.82-.01-1.49-2.01.37-2.53-.49-2.69-.94-.09-.23-.48-.94-.82-1.13-.28-.15-.68-.52-.01-.53.63-.01 1.08.58 1.23.82.72 1.21 1.87.87 2.33.66.07-.52.28-.87.51-1.07-1.78-.2-3.64-.89-3.64-3.95 0-.87.31-1.59.82-2.15-.08-.2-.36-1.02.08-2.12 0 0 .67-.21 2.2.82.64-.18 1.32-.27 2-.27.68 0 1.36.09 2 .27 1.53-1.04 2.2-.82 2.2-.82.44 1.1.16 1.92.08 2.12.51.56.82 1.27.82 2.15 0 3.07-1.87 3.75-3.65 3.95.29.25.54.73.54 1.48 0 1.07-.01 1.93-.01 2.2 0 .21.15.46.55.38A8.013 8.013 0 0 0 16 8c0-4.42-3.58-8-8-8z"
                        }
                    }
                }
            }

            LinkButton {
                text: "Buy me a coffee"
                url: "https://ko-fi.com/asteriau"

                Shape {
                    width: 18
                    height: 18
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        scale: Qt.size(18 / 16, 18 / 16)
                        strokeWidth: 1.5
                        strokeColor: Look.c.fg
                        fillColor: "transparent"
                        joinStyle: ShapePath.RoundJoin
                        PathSvg {
                            path: "M1.75 4.75h9.5v4.5a3.5 3.5 0 0 1-3.5 3.5h-2.5a3.5 3.5 0 0 1-3.5-3.5z M11.25 6.25h1.25a2 2 0 0 1 0 4h-1.4"
                        }
                    }
                    ShapePath {
                        scale: Qt.size(18 / 16, 18 / 16)
                        strokeWidth: -1
                        fillColor: Theme.c.red
                        PathSvg {
                            path: "M6.5 11 4.75 9.35a1.05 1.05 0 0 1 1.75-1.2 1.05 1.05 0 0 1 1.75 1.2z"
                        }
                    }
                }
            }
        }
    }

    component LinkButton: Rectangle {
        id: btn
        property string text
        property string url
        default property alias glyph: glyphBox.data

        width: inner.implicitWidth + 26
        height: 34
        radius: 10
        color: bh.hovered ? Qt.tint(Look.c.p4, Theme.alpha(Look.c.fg, 0.06)) : Look.c.p4

        Row {
            id: inner
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            Item {
                id: glyphBox
                anchors.verticalCenter: parent.verticalCenter
                width: 18
                height: 18
            }

            Label {
                anchors.verticalCenter: parent.verticalCenter
                size: 14
                weight: 450
                text: btn.text
            }
        }

        HoverHandler {
            id: bh
            cursorShape: Qt.PointingHandCursor
        }

        TapHandler {
            onTapped: Quickshell.execDetached(["xdg-open", btn.url])
        }
    }
}
