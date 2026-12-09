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

    Connections {
        target: ShellState
        function onSidebarChanged() {
            if (ShellState.sidebar)
                root.loaded = true;
            else
                unload.restart();
        }
    }

    Timer {
        id: unload
        interval: 260
        onTriggered: if (!ShellState.sidebar)
            root.loaded = false
    }

    LazyLoader {
        active: root.loaded

        Sheet {
            id: win

            property string hoverName: ""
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

                    Flickable {
                        visible: win.menu !== ""
                        opacity: win.fresh
                        layer.enabled: win.fresh < 1
                        width: parent.width
                        height: Math.min(460, menuBody.implicitHeight) + 10
                        contentHeight: menuBody.implicitHeight
                        topMargin: 2
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds

                        Loader {
                            id: menuBody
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
                        height: list.count ? list.height + 8 : 0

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

                            Connections {
                                target: Notifs
                                function onGroupsChanged() {
                                    keys.sync(Notifs.groups.map(g => g.app));
                                }
                            }
                            Component.onCompleted: keys.sync(Notifs.groups.map(g => g.app))

                            remove: Transition {
                                NumberAnimation {
                                    property: "opacity"
                                    to: 0
                                    duration: 200
                                    easing.type: Easing.BezierSpline
                                    easing.bezierCurve: Theme.curves.acc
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
                            readonly property string line: win.hoverName || N.count(Notifs.list.length)

                            x: 14
                            width: 236
                            height: 44

                            onLineChanged: {
                                face = 1 - face;
                                (face ? s1 : s0).text = line;
                            }
                            Component.onCompleted: s0.text = line

                            Label {
                                id: s0
                                height: 44
                                size: 14
                                style: Text.Normal
                                color: Theme.c.fg2
                                textFormat: Text.StyledText
                                opacity: slot.face === 0 ? 1 : 0
                                Behavior on opacity {
                                    NumberAnimation {
                                        duration: 260
                                        easing.type: Easing.BezierSpline
                                        easing.bezierCurve: Theme.curves.ease
                                    }
                                }
                            }

                            Label {
                                id: s1
                                height: 44
                                size: 14
                                style: Text.Normal
                                color: Theme.c.fg2
                                textFormat: Text.StyledText
                                opacity: slot.face === 1 ? 1 : 0
                                Behavior on opacity {
                                    NumberAnimation {
                                        duration: 260
                                        easing.type: Easing.BezierSpline
                                        easing.bezierCurve: Theme.curves.ease
                                    }
                                }
                            }
                        }

                        Item {
                            anchors.right: bell.left
                            y: 4
                            width: clearText.implicitWidth + 24
                            height: 36
                            opacity: Notifs.list.length ? 1 : 0
                            enabled: Notifs.list.length > 0
                            Behavior on opacity {
                                NumberAnimation {
                                    duration: 200
                                    easing.type: Easing.BezierSpline
                                    easing.bezierCurve: Theme.curves.effects
                                }
                            }

                            Rectangle {
                                anchors.fill: parent
                                radius: 8
                                color: Theme.c.p3
                                opacity: clearHover.hovered ? 1 : 0
                                Behavior on opacity {
                                    NumberAnimation {
                                        duration: 150
                                    }
                                }
                            }

                            Label {
                                id: clearText
                                anchors.centerIn: parent
                                size: 14
                                style: Text.Normal
                                color: clearHover.hovered ? Theme.c.fg : Theme.c.fg2
                                text: "Clear all"
                            }

                            HoverHandler {
                                id: clearHover
                                cursorShape: Qt.PointingHandCursor
                            }

                            TapHandler {
                                onTapped: Notifs.clear()
                            }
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

                        Toggle {
                            name: "Internet"
                            lit: win.menu === "net"
                            onMenu: win.openMenu("net")
                            onIcon: Net.icon
                            offIcon: Net.icon
                            on: Net.enabled
                            status: Net.kind
                            onFlip: Net.setEnabled(!Net.enabled)
                            onHoveredChanged: win.hoverName = hovered ? "<font color=\"" + Theme.c.fg + "\">Internet</font>&nbsp;&nbsp;" + status : ""
                        }

                        Toggle {
                            name: "Bluetooth"
                            lit: win.menu === "bt"
                            onMenu: win.openMenu("bt")
                            onIcon: "bluetooth"
                            offIcon: "bluetooth_disabled"
                            on: Bt.on
                            status: on ? "On" : "Off"
                            onFlip: Bt.setEnabled(!Bt.on)
                            onHoveredChanged: win.hoverName = hovered ? "<font color=\"" + Theme.c.fg + "\">Bluetooth</font>&nbsp;&nbsp;" + status : ""
                        }

                        Toggle {
                            name: "Keep awake"
                            lit: win.menu === "awake"
                            onMenu: win.openMenu("awake")
                            onIcon: "coffee"
                            offIcon: "coffee"
                            on: KeepAwake.on
                            status: on ? (KeepAwake.until ? "Until " + Qt.formatTime(new Date(KeepAwake.until), "hh:mm") : "On") : "Off"
                            onFlip: KeepAwake.set(!KeepAwake.on, KeepAwake.minutes)
                            onHoveredChanged: win.hoverName = hovered ? "<font color=\"" + Theme.c.fg + "\">Keep awake</font>&nbsp;&nbsp;" + status : ""
                        }

                        Toggle {
                            name: "Microphone"
                            lit: win.menu === "mic"
                            onMenu: win.openMenu("mic")
                            onIcon: "mic"
                            offIcon: "mic_off"
                            on: !(Audio.source?.audio?.muted ?? false)
                            status: on ? "On" : "Muted"
                            onFlip: if (Audio.source?.audio)
                                Audio.source.audio.muted = on
                            onHoveredChanged: win.hoverName = hovered ? "<font color=\"" + Theme.c.fg + "\">Microphone</font>&nbsp;&nbsp;" + status : ""
                        }

                        Toggle {
                            name: "Sound"
                            lit: win.menu === "snd"
                            onMenu: win.openMenu("snd")
                            onIcon: "volume_up"
                            offIcon: "volume_off"
                            on: !Audio.muted
                            status: on ? "On" : "Muted"
                            onFlip: if (Audio.sink?.audio)
                                Audio.sink.audio.muted = on
                            onHoveredChanged: win.hoverName = hovered ? "<font color=\"" + Theme.c.fg + "\">Sound</font>&nbsp;&nbsp;" + status : ""
                        }

                        Toggle {
                            name: "Night light"
                            lit: win.menu === "night"
                            onMenu: win.openMenu("night")
                            onIcon: "bedtime"
                            offIcon: "bedtime"
                            on: Night.on
                            status: on ? "On" : "Off"
                            onFlip: Night.on = !Night.on
                            onHoveredChanged: win.hoverName = hovered ? "<font color=\"" + Theme.c.fg + "\">Night light</font>&nbsp;&nbsp;" + status : ""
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
