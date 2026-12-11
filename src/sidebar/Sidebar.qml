import QtQuick
import Quickshell
import Quickshell.Io
import qs.common
import qs.core
import qs.notif
import qs.services
import qs.widgets
import "../notif/notif.js" as N

Scope {
    id: root

    property bool loaded: false

    Timer {
        running: true
        interval: 800
        onTriggered: root.loaded = true
    }

    component Face: Row {
        property string head
        property string tail
        property bool shown

        height: 44
        spacing: 8
        opacity: shown ? 1 : 0
        Behavior on opacity {
            NumberAnimation {
                duration: 260
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curves.ease
            }
        }

        Label {
            visible: text !== ""
            height: 44
            size: 14
            text: parent.head
        }

        Label {
            height: 44
            size: 14
            color: Theme.c.fg2
            text: parent.tail
        }
    }

    Connections {
        target: ShellState
        function onSidebarChanged() {
            if (ShellState.sidebar)
                root.loaded = true;
        }
    }

    LazyLoader {
        active: root.loaded

        Sheet {
            id: win

            property Item hoverTg: null
            property string menu: ""
            readonly property var titles: ({
                    net: "Internet",
                    bt: "Bluetooth",
                    awake: "Keep awake",
                    mic: "Microphone",
                    snd: "Sound",
                    night: "Night light"
                })
            readonly property int uptime: up.seconds

            function openMenu(id: string): void {
                menu = menu === id ? "" : id;
            }

            property real fresh: 1

            onMenuChanged: swap.restart()
            onVisibleChanged: if (!visible)
                menu = ""

            SequentialAnimation {
                id: swap
                PropertyAction {
                    target: win
                    property: "fresh"
                    value: 0
                }
                PauseAnimation {
                    duration: 60
                }
                NumberAnimation {
                    target: win
                    property: "fresh"
                    to: 1
                    duration: 200
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.curves.effects
                }
            }

            name: "sidebar"
            want: ShellState.sidebar
            source: "status"
            floating: true
            sheetWidth: 400
            fullH: content.implicitHeight + 20
            onDismissed: ShellState.sidebar = false

            QtObject {
                id: up
                property int seconds: 0
            }

            FileView {
                id: uptimeFile
                path: "/proc/uptime"
                blockLoading: true
                printErrors: false
            }

            Timer {
                running: win.open
                interval: 30000
                repeat: true
                triggeredOnStart: true
                onTriggered: {
                    uptimeFile.reload();
                    up.seconds = parseFloat(uptimeFile.text()) || 0;
                }
            }

            Item {
                anchors.fill: parent
                focus: true
                Keys.onEscapePressed: {
                    if (win.menu)
                        win.menu = "";
                    else
                        ShellState.sidebar = false;
                }

                Column {
                    id: content

                    x: 10
                    y: 10
                    width: 380

                    Item {
                        visible: win.menu !== ""
                        opacity: win.fresh
                        layer.enabled: win.fresh < 1
                        width: parent.width
                        height: 44

                        Label {
                            x: 14
                            height: 44
                            style: Text.Normal
                            weight: 560
                            text: win.titles[win.menu] ?? ""
                        }

                        IconButton {
                            anchors.right: parent.right
                            anchors.rightMargin: 8
                            y: 4
                            glyph: "close"
                            onPicked: win.menu = ""
                        }
                    }

                    Item {
                        visible: win.menu !== ""
                        opacity: win.fresh
                        layer.enabled: win.fresh < 1
                        width: parent.width
                        height: menuBody.implicitHeight + 2

                        Loader {
                            id: menuBody
                            y: 2
                            width: 380
                            sourceComponent: ({
                                    net: netMenu,
                                    bt: btMenu,
                                    awake: awakeMenu,
                                    mic: micMenu,
                                    snd: sndMenu,
                                    night: nightMenu
                                })[win.menu] ?? null
                        }
                    }

                    Item {
                        visible: win.menu === ""
                        opacity: win.fresh
                        layer.enabled: win.fresh < 1
                        width: parent.width
                        height: 44

                        Label {
                            x: 14
                            height: 44
                            style: Text.Normal
                            color: Theme.c.fg2
                            text: N.uptime(win.uptime)
                        }

                        IconButton {
                            anchors.right: parent.right
                            anchors.rightMargin: 8
                            y: 4
                            glyph: "settings"
                            onPicked: {
                                ShellState.sidebar = false;
                                Quickshell.execDetached([Quickshell.env("TACHYON_BIN") || "tachyon", "settings"]);
                            }
                        }
                    }

                    Item {
                        visible: win.menu === ""
                        opacity: win.fresh
                        layer.enabled: win.fresh < 1
                        width: parent.width
                        height: list.count ? list.height + 8 : 92

                        Column {
                            id: empty
                            property bool dnd: Notifs.dnd
                            property real face: 1
                            anchors.centerIn: parent
                            anchors.verticalCenterOffset: 3
                            spacing: 8
                            opacity: list.count ? 0 : 1
                            visible: opacity > 0

                            Connections {
                                target: Notifs
                                function onDndChanged() {
                                    if (empty.opacity > 0)
                                        quiet.restart();
                                    else
                                        empty.dnd = Notifs.dnd;
                                }
                            }

                            SequentialAnimation {
                                id: quiet
                                NumberAnimation { target: empty; property: "face"; to: 0; duration: 110; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.exit }
                                ScriptAction { script: empty.dnd = Notifs.dnd }
                                NumberAnimation { target: empty; property: "face"; to: 1; duration: 220; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.effects }
                            }

                            Behavior on opacity {
                                NumberAnimation {
                                    duration: 200
                                    easing.type: Easing.BezierSpline
                                    easing.bezierCurve: Theme.curves.effects
                                }
                            }

                            Icon {
                                anchors.horizontalCenter: parent.horizontalCenter
                                name: empty.dnd ? "notifications_paused" : "notifications"
                                opacity: empty.face
                                size: 26
                                color: Theme.c.fg3
                            }

                            Label {
                                anchors.horizontalCenter: parent.horizontalCenter
                                style: Text.Normal
                                size: 14
                                color: Theme.c.fg2
                                text: empty.dnd ? "Notifications paused" : "No notifications"
                                opacity: empty.face
                            }
                        }

                        ListView {
                            id: list

                            y: 2
                            width: parent.width
                            height: Math.min(292, contentHeight)
                            spacing: 2
                            clip: true
                            boundsBehavior: Flickable.StopAtBounds
                            model: Keyed {
                                id: keys
                            }

                            property bool armed: false
                            property Item follow: null
                            property real from: 0

                            function reveal(c: Item): void {
                                follow = c;
                                from = contentY;
                                trail.restart();
                            }

                            function track(): void {
                                if (!follow)
                                    return;
                                const top = follow.y;
                                const below = follow.y + follow.height < originY + contentHeight - 1 ? 36 : 0;
                                const to = Math.min(Math.max(from, top + follow.height + below - height), top - (top > originY ? 36 : 0), originY + contentHeight - height);
                                if (to > from + .5)
                                    contentY = to;
                            }

                            onContentHeightChanged: track()

                            Timer {
                                id: trail
                                interval: 520
                                onTriggered: {
                                    list.track();
                                    list.follow = null;
                                }
                            }

                            Connections {
                                target: Notifs
                                function onGroupsChanged() {
                                    keys.sync(Notifs.groups.map(g => g.app));
                                }
                            }
                            Component.onCompleted: {
                                keys.sync(Notifs.groups.map(g => g.app));
                                armed = true;
                            }

                            Transition {
                                id: arrive
                                SequentialAnimation {
                                    PropertyAction {
                                        property: "opacity"
                                        value: 0
                                    }
                                    PauseAnimation {
                                        duration: (arrive.ViewTransition.index - arrive.ViewTransition.targetIndexes[0]) * 50
                                    }
                                    ParallelAnimation {
                                        NumberAnimation {
                                            property: "opacity"
                                            to: 1
                                            duration: 340
                                            easing.type: Easing.BezierSpline
                                            easing.bezierCurve: Theme.curves.ease
                                        }
                                        NumberAnimation {
                                            property: "x"
                                            from: 28
                                            to: 0
                                            duration: 340
                                            easing.type: Easing.BezierSpline
                                            easing.bezierCurve: Theme.curves.ease
                                        }
                                    }
                                }
                            }

                            add: armed ? arrive : null
                            remove: Transition {
                                NumberAnimation {
                                    property: "x"
                                    to: 440
                                    duration: 220
                                    easing.type: Easing.BezierSpline
                                    easing.bezierCurve: Theme.curves.ease
                                }
                                NumberAnimation {
                                    property: "opacity"
                                    to: 0
                                    duration: 220
                                    easing.type: Easing.BezierSpline
                                    easing.bezierCurve: Theme.curves.ease
                                }
                            }
                            removeDisplaced: Transition {
                                SequentialAnimation {
                                    PauseAnimation {
                                        duration: 220
                                    }
                                    NumberAnimation {
                                        property: "y"
                                        duration: 200
                                        easing.type: Easing.BezierSpline
                                        easing.bezierCurve: Theme.curves.ease
                                    }
                                }
                            }
                            displaced: Transition {
                                NumberAnimation {
                                    property: "y"
                                    duration: 400
                                    easing.type: Easing.BezierSpline
                                    easing.bezierCurve: Theme.curves.dec
                                }
                            }

                            delegate: Card {
                                id: card
                                required property string key
                                readonly property var g: Notifs.groups.find(x => x.app === key) ?? null
                                group: g ?? {
                                    app: key,
                                    items: [
                                        {
                                            n: null,
                                            time: 0
                                        }
                                    ]
                                }
                                inList: true
                                visible: g !== null
                                onOpenChanged: if (open)
                                    list.reveal(card)
                                onHeightChanged: if (list.follow === card)
                                    list.track()
                            }
                        }

                        Rectangle {
                            y: list.y
                            width: parent.width
                            height: 36
                            opacity: list.contentY > 1 ? 1 : 0
                            Behavior on opacity {
                                NumberAnimation {
                                    duration: 200
                                    easing.type: Easing.BezierSpline
                                    easing.bezierCurve: Theme.curves.effects
                                }
                            }
                            gradient: Gradient {
                                GradientStop {
                                    position: 0
                                    color: Theme.c.bg
                                }
                                GradientStop {
                                    position: 1
                                    color: Theme.alpha(Theme.c.bg, 0)
                                }
                            }
                        }

                        Rectangle {
                            y: list.y + list.height - height
                            width: parent.width
                            height: 36
                            opacity: list.contentY + list.height < list.contentHeight - 1 ? 1 : 0
                            Behavior on opacity {
                                NumberAnimation {
                                    duration: 200
                                    easing.type: Easing.BezierSpline
                                    easing.bezierCurve: Theme.curves.effects
                                }
                            }
                            gradient: Gradient {
                                GradientStop {
                                    position: 0
                                    color: Theme.alpha(Theme.c.bg, 0)
                                }
                                GradientStop {
                                    position: 1
                                    color: Theme.c.bg
                                }
                            }
                        }
                    }

                    Item {
                        visible: win.menu === ""
                        width: parent.width
                        height: 44

                        Item {
                            id: slot

                            property int face: 0
                            readonly property string head: win.hoverTg?.name ?? ""
                            readonly property string tail: win.hoverTg?.status ?? (Notifs.list.length ? N.count(Notifs.list.length) : "")
                            readonly property string line: head + "\n" + tail

                            x: 14
                            width: 236
                            height: 44

                            onLineChanged: {
                                face = 1 - face;
                                const f = face ? s1 : s0;
                                f.head = head;
                                f.tail = tail;
                            }
                            Component.onCompleted: {
                                s0.head = head;
                                s0.tail = tail;
                            }

                            Face {
                                id: s0
                                shown: slot.face === 0
                            }

                            Face {
                                id: s1
                                shown: slot.face === 1
                            }
                        }

                        TextButton {
                            anchors.right: bell.left
                            y: 4
                            text: "Clear all"
                            opacity: Notifs.list.length ? 1 : 0
                            enabled: Notifs.list.length > 0
                            Behavior on opacity {
                                NumberAnimation {
                                    duration: 200
                                    easing.type: Easing.BezierSpline
                                    easing.bezierCurve: Theme.curves.effects
                                }
                            }
                            onPicked: Notifs.clear()
                        }

                        IconButton {
                            id: bell
                            anchors.right: parent.right
                            anchors.rightMargin: 8
                            y: 4
                            glyph: "notifications_paused"
                            pressed: Notifs.dnd
                            onPicked: Notifs.dnd = !Notifs.dnd
                        }
                    }

                    Row {
                        topPadding: win.menu ? 8 : 2
                        spacing: 4

                        HoverHandler {
                            onHoveredChanged: if (!hovered)
                                win.hoverTg = null
                        }

                        Toggle {
                            id: tgNet
                            name: "Internet"
                            lit: win.menu === "net"
                            onMenu: win.openMenu("net")
                            onIcon: Net.icon
                            offIcon: Net.icon
                            on: Net.enabled
                            status: Net.kind
                            onFlip: Net.setEnabled(!Net.enabled)
                            onHoveredChanged: if (hovered)
                                win.hoverTg = tgNet
                        }

                        Toggle {
                            id: tgBt
                            name: "Bluetooth"
                            lit: win.menu === "bt"
                            onMenu: win.openMenu("bt")
                            onIcon: "bluetooth"
                            offIcon: "bluetooth_disabled"
                            on: Bt.on
                            status: on ? "On" : "Off"
                            onFlip: Bt.setEnabled(!Bt.on)
                            onHoveredChanged: if (hovered)
                                win.hoverTg = tgBt
                        }

                        Toggle {
                            id: tgAwake
                            name: "Keep awake"
                            lit: win.menu === "awake"
                            onMenu: win.openMenu("awake")
                            onIcon: "coffee"
                            offIcon: "coffee"
                            on: KeepAwake.on
                            status: on ? (KeepAwake.until ? "Until " + Qt.formatTime(new Date(KeepAwake.until), "hh:mm") : "On") : "Off"
                            onFlip: KeepAwake.set(!KeepAwake.on, KeepAwake.minutes)
                            onHoveredChanged: if (hovered)
                                win.hoverTg = tgAwake
                        }

                        Toggle {
                            id: tgMic
                            name: "Microphone"
                            lit: win.menu === "mic"
                            onMenu: win.openMenu("mic")
                            onIcon: "mic"
                            offIcon: "mic_off"
                            on: !(Audio.source?.audio?.muted ?? false)
                            status: on ? "On" : "Muted"
                            onFlip: if (Audio.source?.audio)
                                Audio.source.audio.muted = on
                            onHoveredChanged: if (hovered)
                                win.hoverTg = tgMic
                        }

                        Toggle {
                            id: tgSnd
                            name: "Sound"
                            lit: win.menu === "snd"
                            onMenu: win.openMenu("snd")
                            onIcon: "volume_up"
                            offIcon: "volume_off"
                            on: !Audio.muted
                            status: on ? "On" : "Muted"
                            onFlip: if (Audio.sink?.audio)
                                Audio.sink.audio.muted = on
                            onHoveredChanged: if (hovered)
                                win.hoverTg = tgSnd
                        }

                        Toggle {
                            id: tgNight
                            name: "Night light"
                            lit: win.menu === "night"
                            onMenu: win.openMenu("night")
                            onIcon: "bedtime"
                            offIcon: "bedtime"
                            on: Night.on
                            status: on ? "On" : "Off"
                            onFlip: Night.on = !Night.on
                            onHoveredChanged: if (hovered)
                                win.hoverTg = tgNight
                        }
                    }
                }
            }

            Component {
                id: netMenu
                NetMenu {}
            }

            Component {
                id: btMenu
                BtMenu {}
            }

            Component {
                id: awakeMenu
                AwakeMenu {}
            }

            Component {
                id: micMenu
                AudioMenu {
                    input: true
                }
            }

            Component {
                id: sndMenu
                AudioMenu {}
            }

            Component {
                id: nightMenu
                NightMenu {}
            }
        }
    }
}
