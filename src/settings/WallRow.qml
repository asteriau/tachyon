import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.common
import qs.widgets

Item {
    id: root

    property string term: ""
    readonly property string path: (Config.options.wallpaper || "").replace(/^~/, Quickshell.env("HOME"))
    readonly property string name: {
        if (!path)
            return "None yet";
        const i = path.lastIndexOf("/");
        return path.slice(i + 1) + ", in " + path.slice(0, i).replace(Quickshell.env("HOME"), "~");
    }
    property string shownName: name
    property var layers: []

    function addPic(now: bool): void {
        if (!path)
            return;
        const img = pic.createObject(frame, { source: "file://" + path, opacity: now ? 1 : 0 });
        layers = layers.concat([img]);
        if (now)
            settle(img);
    }

    function settle(img: Item): void {
        const keep = [];
        for (const l of layers) {
            if (layers.indexOf(l) < layers.indexOf(img))
                l.destroy();
            else
                keep.push(l);
        }
        layers = keep;
    }

    width: parent?.width ?? 0
    height: 117 + 20 + 6
    Component.onCompleted: addPic(true)
    onPathChanged: addPic(false)
    onNameChanged: swap.restart()

    SequentialAnimation {
        id: swap
        NumberAnimation {
            target: words
            property: "opacity"
            to: 0
            duration: 110
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curves.exit
        }
        ScriptAction {
            script: root.shownName = root.name
        }
        NumberAnimation {
            target: words
            property: "opacity"
            to: 1
            duration: 220
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curves.effects
        }
    }

    Component {
        id: pic
        Image {
            id: img
            anchors.fill: parent
            fillMode: Image.PreserveAspectCrop
            sourceSize: Qt.size(416, 234)
            asynchronous: true
            opacity: 0
            onStatusChanged: if (status === Image.Ready && opacity === 0)
                fade.start()
            NumberAnimation {
                id: fade
                target: img
                property: "opacity"
                to: 1
                duration: 300
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curves.ease
                onFinished: root.settle(img)
            }
        }
    }

    ClippingRectangle {
        id: frame
        x: 12
        y: 10
        width: 208
        height: 117
        radius: 10
        color: Look.c.p3
    }

    Rectangle {
        anchors.fill: frame
        radius: 10
        color: "transparent"
        border.width: 1
        border.color: Theme.alpha(Look.c.fg, 0.05)
    }

    Column {
        x: frame.x + frame.width + 20
        width: parent.width - x - 12
        anchors.verticalCenter: frame.verticalCenter

        Column {
            id: words
            width: parent.width
            spacing: 2

            Label {
                size: 14
                text: "Wallpaper"

                Mark {
                    term: root.term
                }
                color: Look.c.fg
            }

            Label {
                width: parent.width
                size: 12
                elide: Text.ElideMiddle
                text: root.shownName
                color: Look.c.fg3
            }
        }

        Item {
            width: 1
            height: 14
        }

        Rectangle {
            width: btn.width + 25
            height: 34
            radius: 8
            color: pickHover.hovered ? Look.c.el3 : Look.c.el2
            Behavior on color {
                ColorAnimation {
                    duration: 200
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.curves.ease
                }
            }

            Row {
                id: btn
                x: 11
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    name: "folder_open"
                    size: 18
                    color: Look.c.fg2
                }

                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    size: 14
                    text: "Choose a picture"
                    color: Look.c.fg
                }
            }

            HoverHandler {
                id: pickHover
                cursorShape: Qt.PointingHandCursor
            }

            TapHandler {
                onTapped: if (!picker.running)
                    picker.running = true
            }
        }
    }

    Process {
        id: picker
        readonly property string from: root.path ? root.path.slice(0, root.path.lastIndexOf("/")) : Quickshell.env("HOME") + "/Pictures"
        command: ["kdialog", "--getopenfilename", from, "image/png image/jpeg image/webp image/bmp", "--title", "Choose wallpaper"]
        stdout: StdioCollector {
            onStreamFinished: if (text.trim())
                Config.set("wallpaper", text.trim())
        }
    }
}
