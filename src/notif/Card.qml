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
        const i = n?.appIcon || (imageIsIcon ? rawImage.slice(13) : "");
        if (i)
            return i.startsWith("/") || i.includes("://") ? i : Quickshell.iconPath(i, true);
        const e = DesktopEntries.heuristicLookup(n?.desktopEntry || group.app);
        return e ? Quickshell.iconPath(e.icon, true) : "";
    }

    signal hovered(bool on)

    width: 380
    implicitHeight: body.implicitHeight + 28
    clip: true
    transform: Translate {
        x: swipe.active ? swipe.activeTranslation.x : root.flung
        Behavior on x {
            enabled: !swipe.active
            NumberAnimation { duration: 250; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.ease }
        }
    }
    opacity: 1 - Math.min(1, Math.abs(swipe.active ? swipe.activeTranslation.x : flung) / 300)

    property real flung: 0

    DragHandler {
        id: swipe
        yAxis.enabled: false
        target: null
        onActiveChanged: {
            if (active)
                return;
            const dx = activeTranslation.x;
            if (Math.abs(dx) > 110) {
                root.flung = dx > 0 ? 420 : -420;
                gone.start();
            }
        }
    }

    Timer {
        id: gone
        interval: 220
        onTriggered: Notifs.dismissApp(root.group.app)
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
        visible: root.inList
        opacity: hover.hovered ? 1 : 0
        Behavior on opacity { Fade {} }
    }

    HoverHandler {
        id: hover
        onHoveredChanged: root.hovered(hovered)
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
            visible: root.image !== "" && root.appIcon !== ""
            x: 22
            y: 22
            width: 19
            height: 19
            radius: 9.5
            color: Theme.c.bg

            IconImage {
                anchors.centerIn: parent
                implicitSize: 16
                source: root.appIcon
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
                name: root.latest.critical ? "warning" : "notifications"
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
                    weight: root.single ? 560 : 450
                    color: root.single ? Theme.c.fg : Theme.c.fg2
                }

                Label {
                    id: when
                    height: 24
                    style: Text.Normal
                    size: 12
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
                    opacity: chevHover.hovered ? 1 : 0
                    Behavior on opacity { Fade {} }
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
            height: root.open ? full.implicitHeight : 20

            Label {
                width: parent.width
                height: 20
                style: Text.Normal
                size: 14
                color: Theme.c.fg2
                text: (root.n?.body ?? "").replace(/\n/g, " ")
                elide: Text.ElideRight
                opacity: root.open ? 0 : 1
                Behavior on opacity { Fade {} }
            }

            Label {
                id: full
                width: parent.width
                style: Text.Normal
                size: 14
                color: Theme.c.fg2
                text: root.n?.body ?? ""
                wrapMode: Text.Wrap
                lineHeight: 20
                lineHeightMode: Text.FixedHeight
                verticalAlignment: Text.AlignTop
                opacity: root.open ? 1 : 0
                Behavior on opacity { Fade {} }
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
                    readonly property bool shown: root.open || index < 2

                    width: parent.width
                    height: shown ? (root.open ? Math.max(20, wrapped.implicitHeight) : 20) : 0
                    visible: height > 0
                    opacity: shown ? (index === 1 && !root.open ? .5 : 1) : 0
                    Behavior on opacity { Fade {} }

                    Label {
                        id: who
                        height: 20
                        style: Text.Normal
                        size: 14
                        weight: 560
                        text: line.modelData.n?.summary ?? ""
                    }

                    Label {
                        id: wrapped
                        x: who.implicitWidth + 8
                        width: parent.width - x
                        style: Text.Normal
                        size: 14
                        color: Theme.c.fg2
                        text: (line.modelData.n?.body ?? "").replace(/\n/g, " ")
                        elide: root.open ? Text.ElideNone : Text.ElideRight
                        wrapMode: root.open ? Text.Wrap : Text.NoWrap
                        maximumLineCount: root.open ? 20 : 1
                        lineHeight: 20
                        lineHeightMode: Text.FixedHeight
                        verticalAlignment: Text.AlignTop
                    }
                }
            }
        }

        Item {
            width: parent.width
            height: root.open ? 42 : 0
            opacity: root.open ? 1 : 0
            visible: opacity > 0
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

    TapHandler {
        gesturePolicy: TapHandler.ReleaseWithinBounds
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        onTapped: (p, button) => {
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
