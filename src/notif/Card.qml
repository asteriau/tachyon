import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Notifications
import qs.common
import qs.services
import qs.widgets
import "notif.js" as N

Item {
    id: root

    required property var group
    property bool inList: false
    property bool open: false
    readonly property var items: group.items
    readonly property var latest: items[0]
    readonly property Notification n: latest.n
    readonly property bool single: items.length === 1
    readonly property string rawImage: n?.image ?? ""
    readonly property bool imageIsIcon: rawImage.startsWith("image://icon/")
    readonly property string image: imageIsIcon || pic.status === Image.Error ? "" : rawImage
    readonly property string appIcon: {
        if (glyph)
            return "";
        const i = n?.appIcon || (imageIsIcon ? rawImage.slice(13) : "");
        if (i)
            return i.startsWith("/") || i.includes("://") ? i : Quickshell.iconPath(i, true);
        const e = DesktopEntries.heuristicLookup(n?.desktopEntry || group.app);
        return e ? Quickshell.iconPath(e.icon, true) : "";
    }

    readonly property string glyph: ({ Screenshot: "photo_camera", Recorder: String.fromCodePoint(0xf679) })[group.app] ?? ""

    signal hovered(bool on)

    width: 380
    implicitHeight: (open || !lay ? body.implicitHeight : shut) + 28
    clip: true
    transform: Translate {
        x: root.inList ? root.dx : 0
    }
    opacity: inList ? fade : 1

    readonly property real lh: 20.3
    readonly property real fw: inList ? 410 : 400
    readonly property real shut: 24 + (single ? 1 + lh : Math.min(2, items.length) * (3 + lh))
    property bool lay: false
    property real dx: 0
    property int dir: 1
    readonly property real fade: Math.max(.15, 1 - Math.abs(dx) / 260)

    onOpenChanged: {
        if (open) {
            settle.stop();
            lay = true;
        } else {
            settle.restart();
        }
    }

    Timer {
        id: settle
        interval: 500
        onTriggered: root.lay = false
    }

    DragHandler {
        id: swipe
        yAxis.enabled: false
        target: null
        onActiveTranslationChanged: {
            if (active)
                root.dx = activeTranslation.x;
        }
        onActiveChanged: {
            if (active) {
                back.stop();
                return;
            }
            if (Math.abs(root.dx) > 70) {
                root.dir = root.dx < 0 ? -1 : 1;
                if (root.inList)
                    fling.start();
                else
                    Notifs.dismissApp(root.group.app);
                return;
            }
            back.start();
            if (!hover.hovered)
                root.hovered(false);
        }
    }

    NumberAnimation {
        id: back
        target: root
        property: "dx"
        to: 0
        duration: 200
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.curves.ease
    }

    ParallelAnimation {
        id: fling
        onFinished: Notifs.dismissApp(root.group.app)

        NumberAnimation {
            target: root
            property: "dx"
            to: 440 * root.dir
            duration: 220
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curves.ease
        }
        NumberAnimation {
            target: root
            property: "opacity"
            to: 0
            duration: 220
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curves.ease
        }
    }

    property bool ready: false

    Timer {
        running: true
        interval: 60
        onTriggered: root.ready = true
    }

    Behavior on implicitHeight {
        enabled: root.ready
        NumberAnimation {
            duration: 500
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curves.spatial
        }
    }

    component Fade: NumberAnimation {
        duration: 200
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.curves.effects
    }

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: Theme.c.p2
        visible: root.inList && hover.hovered
    }

    HoverHandler {
        id: hover
        onHoveredChanged: {
            if (hovered || !swipe.active)
                root.hovered(hovered);
        }
    }

    Item {
        x: 14
        y: 14
        width: 36
        height: 36

        ClippingRectangle {
            visible: root.image !== ""
            anchors.fill: parent
            radius: 8
            color: "transparent"

            Image {
                id: pic
                anchors.fill: parent
                source: root.imageIsIcon ? "" : root.rawImage
                sourceSize: Qt.size(72, 72)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: false
            }
        }

        Rectangle {
            visible: root.image !== "" && (root.appIcon !== "" || root.glyph !== "")
            x: 22
            y: 22
            width: 19
            height: 19
            radius: 9.5
            color: Theme.c.bg

            IconImage {
                visible: root.appIcon !== ""
                anchors.centerIn: parent
                implicitSize: 16
                source: root.appIcon
            }

            Icon {
                visible: root.appIcon === ""
                anchors.centerIn: parent
                name: root.glyph
                size: 13
                fill: 1
                style: Text.Normal
                color: Theme.c.fg
            }
        }

        IconImage {
            visible: root.image === "" && root.appIcon !== ""
            anchors.fill: parent
            source: root.appIcon
        }

        Rectangle {
            visible: root.image === "" && root.appIcon === ""
            anchors.fill: parent
            radius: 18
            color: root.latest.critical ? Theme.alpha(Theme.c.red, .16) : Theme.c.p3

            Icon {
                anchors.centerIn: parent
                name: root.latest.critical ? "warning" : root.glyph || "notifications"
                size: 20
                style: Text.Normal
                color: root.latest.critical ? Theme.c.red : Theme.c.fg2
            }
        }
    }

    Column {
        id: body

        x: 62
        y: 14
        width: 304

        Item {
            width: parent.width
            height: 24

            Row {
                height: 24
                spacing: 8
                width: parent.width - chev.width - 8

                Label {
                    height: 24
                    width: Math.min(implicitWidth, parent.width - when.implicitWidth - 8)
                    elide: Text.ElideRight
                    style: Text.Normal
                    text: root.single ? root.n?.summary ?? "" : root.group.app
                    size: root.single ? 15 : 14
                    weight: root.single ? 560 : root.fw
                    color: root.single ? Theme.c.fg : Theme.c.fg2
                }

                Label {
                    id: when
                    height: 24
                    style: Text.Normal
                    size: 12
                    weight: root.fw
                    color: Theme.c.fg3
                    text: N.ago(root.latest.time, Notifs.now)
                }
            }

            Item {
                id: chev

                anchors.right: parent.right
                width: chevRow.implicitWidth + (root.single ? 6 : 11)
                height: 24

                Rectangle {
                    anchors.fill: parent
                    radius: 12
                    color: Theme.c.p3
                    visible: chevHover.hovered
                }

                Row {
                    id: chevRow
                    x: root.single ? 3 : 8
                    height: 24
                    spacing: 1

                    Label {
                        visible: !root.single
                        height: 24
                        style: Text.Normal
                        size: 12
                        weight: root.fw
                        color: chevHover.hovered ? Theme.c.fg : Theme.c.fg3
                        text: root.items.length
                    }

                    Icon {
                        height: 24
                        name: "expand_more"
                        size: 18
                        style: Text.Normal
                        color: chevHover.hovered ? Theme.c.fg : Theme.c.fg3
                        rotation: root.open ? 180 : 0
                        Behavior on rotation { NumberAnimation { duration: 350; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.ease } }
                    }
                }

                HoverHandler {
                    id: chevHover
                    cursorShape: Qt.PointingHandCursor
                }

                TapHandler {
                    onTapped: root.open = !root.open
                }
            }
        }

        Item {
            visible: root.single
            width: parent.width
            height: (root.lay ? full.implicitHeight : root.lh) + 1

            Label {
                y: 1
                width: parent.width
                height: root.lh
                style: Text.Normal
                size: 14
                weight: root.fw
                color: Theme.c.fg2
                text: (root.n?.body ?? "").replace(/\n/g, " ")
                elide: Text.ElideRight
                lineHeight: root.lh
                lineHeightMode: Text.FixedHeight
                verticalAlignment: Text.AlignTop
                opacity: root.open ? 0 : 1
                Behavior on opacity {
                    id: shortFade
                    Fade {
                        easing.bezierCurve: shortFade.targetValue > 0 ? Theme.curves.effects : Theme.curves.exit
                    }
                }
            }

            Label {
                id: full
                y: 1
                visible: root.lay
                width: parent.width
                style: Text.Normal
                size: 14
                weight: root.fw
                color: Theme.c.fg2
                text: root.n?.body ?? ""
                wrapMode: Text.Wrap
                lineHeight: root.lh
                lineHeightMode: Text.FixedHeight
                verticalAlignment: Text.AlignTop
                opacity: root.open ? 1 : 0
                Behavior on opacity {
                    id: fullFade
                    Fade {
                        easing.bezierCurve: fullFade.targetValue > 0 ? Theme.curves.effects : Theme.curves.exit
                    }
                }
            }
        }

        Column {
            visible: !root.single
            width: parent.width
            spacing: 3
            topPadding: 3

            Repeater {
                model: root.single ? [] : root.items

                Item {
                    id: line

                    required property var modelData
                    required property int index
                    readonly property bool shown: root.lay || index < 2

                    width: parent.width
                    height: shown ? (root.open ? Math.max(root.lh, wrapped.implicitHeight) : root.lh) : 0
                    visible: height > 0
                    opacity: root.open || index < 2 ? (index === 1 && !root.open ? .5 : 1) : 0
                    Behavior on opacity { Fade {} }

                    Label {
                        id: who
                        height: root.lh
                        style: Text.Normal
                        size: 14
                        weight: 560
                        lineHeight: root.lh
                        lineHeightMode: Text.FixedHeight
                        verticalAlignment: Text.AlignTop
                        text: line.modelData.n?.summary ?? ""
                    }

                    Label {
                        id: wrapped
                        x: who.implicitWidth + 8
                        width: parent.width - x
                        style: Text.Normal
                        size: 14
                        weight: root.fw
                        color: Theme.c.fg2
                        text: (line.modelData.n?.body ?? "").replace(/\n/g, " ")
                        elide: root.open ? Text.ElideNone : Text.ElideRight
                        wrapMode: root.open ? Text.Wrap : Text.NoWrap
                        maximumLineCount: root.open ? 20 : 1
                        lineHeight: root.lh
                        lineHeightMode: Text.FixedHeight
                        verticalAlignment: Text.AlignTop
                    }
                }
            }
        }

        Item {
            id: actions
            width: parent.width
            height: root.lay ? 42 : 0
            opacity: root.open ? 1 : 0
            visible: root.lay
            Behavior on opacity { Fade {} }

            Row {
                y: 12
                spacing: 6

                Repeater {
                    model: root.n?.actions.filter(a => a.identifier !== "default") ?? []

                    Chip {
                        required property var modelData
                        text: modelData.text
                        onPicked: {
                            modelData.invoke();
                            Notifs.drop(root.n.id);
                        }
                    }
                }
            }

            Row {
                y: 12
                anchors.right: parent.right
                spacing: 6

                Chip {
                    glyph: "content_copy"
                    onPicked: Quickshell.clipboardText = [root.n?.summary, root.n?.body].filter(s => s).join("\n")
                }

                Chip {
                    glyph: "close"
                    onPicked: Notifs.dismissApp(root.group.app)
                }
            }
        }
    }

    function over(it: Item, p: point): bool {
        const at = it.mapFromItem(root, p.x, p.y);
        return it.visible && at.x >= 0 && at.y >= 0 && at.x <= it.width && at.y <= it.height;
    }

    TapHandler {
        gesturePolicy: TapHandler.ReleaseWithinBounds
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        onTapped: (p, button) => {
            if (root.over(chev, p.position) || root.over(actions, p.position))
                return;
            if (button === Qt.MiddleButton) {
                Notifs.dismissApp(root.group.app);
                return;
            }
            if (button === Qt.RightButton) {
                root.open = !root.open;
                return;
            }
            const d = root.n?.actions.find(a => a.identifier === "default");
            if (d) {
                d.invoke();
                Notifs.drop(root.n.id);
            } else {
                root.open = !root.open;
            }
        }
    }
}
