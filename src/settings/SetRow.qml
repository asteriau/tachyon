import QtQuick
import Quickshell
import Quickshell.Io
import qs.common
import qs.widgets
import "pages.js" as P

Item {
    id: root

    required property var row
    property string term: ""
    property bool first: false
    readonly property var o: Config.options
    readonly property bool off: !P.depOn(row.dep, o)
    readonly property real pad: row.indent ? 34 : 16

    function mark(t: string): string {
        const esc = s => s.replace(/&/g, "&amp;").replace(/</g, "&lt;");
        const i = P.at(t, term);
        if (i < 0)
            return esc(t);
        return esc(t.slice(0, i)) + "<span style=\"background-color:" + Theme.alpha(Look.c.accent, 0.3) + "\">" + esc(t.slice(i, i + term.length)) + "</span>" + esc(t.slice(i + term.length));
    }

    width: parent?.width ?? 0
    height: row.t === "wall" ? wall.height : row.t === "prefixes" ? body.height + grid.height : body.height
    opacity: off ? 0.4 : 1
    enabled: !off

    Behavior on opacity {
        NumberAnimation {
            duration: 250
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curves.ease
        }
    }

    Rectangle {
        visible: !root.first
        x: root.pad
        width: parent.width - root.pad - 16
        height: 1
        color: Look.c.hair
    }

    Item {
        id: body
        visible: root.row.t !== "wall"
        width: parent.width
        height: visible ? Math.max(52, words.implicitHeight + 20) : 0

        Column {
            id: words
            x: root.pad
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - root.pad - 16 - (ctl.item?.width ?? 0) - 14
            spacing: 2

            Text {
                width: parent.width
                text: root.mark(root.row.label ?? "")
                textFormat: Text.RichText
                color: Look.c.fg
                font.family: Theme.fontUi
                font.pixelSize: 14
                font.variableAxes: ({ "wght": 450 })
                lineHeightMode: Text.FixedHeight
                lineHeight: 19
                wrapMode: Text.Wrap
                renderType: Text.NativeRendering
            }

            Text {
                width: parent.width
                visible: (root.row.desc ?? "") !== ""
                text: root.mark(root.row.desc ?? "")
                textFormat: Text.RichText
                color: Look.c.fg3
                font.family: Theme.fontUi
                font.pointSize: 9.375
                font.variableAxes: ({ "wght": 410 })
                lineHeightMode: Text.FixedHeight
                lineHeight: 17.5
                wrapMode: Text.Wrap
                renderType: Text.NativeRendering
            }
        }

        Loader {
            id: ctl
            anchors.right: parent.right
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            sourceComponent: ({ sw: toggle, step: stepper, seg: seg, field: field })[root.row.t] ?? null
        }
    }

    Component {
        id: toggle
        Toggle {
            on: !!root.o[root.row.k]
            onFlip: Config.set(root.row.k, !on)
        }
    }

    Component {
        id: stepper
        Stepper {
            row: root.row
            value: root.o[root.row.k]
            onPick: v => Config.set(root.row.k, v)
        }
    }

    Component {
        id: seg
        Seg {
            opts: root.row.opts
            value: root.o[root.row.k]
            onPick: v => Config.set(root.row.k, v)
        }
    }

    Component {
        id: field
        Field {
            width: root.row.w ?? 260
            value: root.o[root.row.k] ?? ""
            placeholder: root.row.ph ?? ""
            onEdited: v => Config.set(root.row.k, v)
        }
    }

    Grid {
        id: grid
        visible: root.row.t === "prefixes"
        x: 16
        y: body.height - 6
        width: parent.width - 32
        height: visible ? implicitHeight + 14 : 0
        columns: 3
        columnSpacing: 28
        rowSpacing: 8

        Repeater {
            model: root.row.t === "prefixes" ? P.prefixes : []

            Item {
                id: pre
                required property var modelData
                width: (grid.width - 56) / 3
                height: 32

                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    size: 14
                    color: Look.c.fg2
                    text: pre.modelData[0]
                }

                Field {
                    anchors.right: parent.right
                    width: 40
                    short: true
                    value: root.o.prefixes[pre.modelData[1]] ?? ""
                    onEdited: v => {
                        const next = Object.assign({}, root.o.prefixes);
                        next[pre.modelData[1]] = v;
                        Config.set("prefixes", next);
                    }
                }
            }
        }
    }

    Item {
        id: wall
        visible: root.row.t === "wall"
        width: parent.width
        height: visible ? 117 + 28 : 0

        Rectangle {
            x: 14
            y: 14
            width: 208
            height: 117
            radius: 10
            color: Look.c.p3
            clip: true

            Image {
                anchors.fill: parent
                source: root.o.wallpaper ? "file://" + root.o.wallpaper.replace(/^~/, Quickshell.env("HOME")) : ""
                sourceSize: Qt.size(416, 234)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                layer.enabled: false
            }

            Rectangle {
                anchors.fill: parent
                radius: 10
                color: "transparent"
                border.width: 1
                border.color: Look.c.hair
            }
        }

        Column {
            x: 14 + 208 + 18
            anchors.verticalCenter: parent.verticalCenter
            spacing: 3

            Text {
                text: root.mark("Current wallpaper")
                textFormat: Text.RichText
                color: Look.c.fg
                font.family: Theme.fontUi
                font.pixelSize: 14
                font.variableAxes: ({ "wght": 450 })
                renderType: Text.NativeRendering
            }

            Text {
                font.family: Theme.fontUi
                font.pointSize: 9.375
                renderType: Text.NativeRendering
                color: Look.c.fg3
                text: {
                    const p = root.o.wallpaper;
                    if (!p)
                        return "None yet";
                    const i = p.lastIndexOf("/");
                    const home = Quickshell.env("HOME");
                    const dir = p.slice(0, i).replace(home, "~");
                    return p.slice(i + 1) + ", in " + dir;
                }
            }

            Item {
                width: 1
                height: 12
            }

            Rectangle {
                width: pickRow.implicitWidth + 26
                height: 34
                radius: 10
                color: pickHover.hovered ? Qt.tint(Look.c.ctl, Theme.alpha(Look.c.fg, 0.06)) : Look.c.ctl

                Row {
                    id: pickRow
                    x: 12
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8

                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: "folder_open"
                        size: 18
                    }

                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        size: 14
                        weight: 450
                        text: "Choose a picture"
                    }
                }

                HoverHandler {
                    id: pickHover
                    cursorShape: Qt.PointingHandCursor
                }

                TapHandler {
                    onTapped: picker.open()
                }
            }
        }

        Process {
            id: picker
            readonly property string cur: (root.o.wallpaper || "").replace(/^~/, Quickshell.env("HOME"))
            readonly property string from: cur ? cur.slice(0, cur.lastIndexOf("/")) : Quickshell.env("HOME") + "/Pictures"
            function open(): void {
                if (!running)
                    running = true;
            }
            command: ["kdialog", "--getopenfilename", from, "image/png image/jpeg image/webp image/bmp", "--title", "Choose wallpaper"]
            stdout: StdioCollector {
                onStreamFinished: if (text.trim()) Config.set("wallpaper", text.trim())
            }
        }
    }
}
