import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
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
        onTriggered: if (!ShellState.sidebar) root.loaded = false
    }

    LazyLoader {
        active: root.loaded

        PanelWindow {
            id: win

            readonly property bool atTop: Config.options.barPos === "top"
            readonly property bool open: ShellState.sidebar && shown
            property bool shown: false
            property string hoverName: ""
            readonly property int uptime: up.seconds

            screen: Screens.list.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Screens.list[0]
            anchors.right: true
            anchors.bottom: !atTop
            anchors.top: atTop
            margins.bottom: 38
            margins.top: 38
            exclusionMode: ExclusionMode.Ignore
            implicitWidth: 400 + 16 + 24
            implicitHeight: content.implicitHeight + 20 + 24
            color: "transparent"
            WlrLayershell.namespace: "tachyon-sidebar"
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

            Component.onCompleted: shown = true

            mask: Region {
                item: sheet
                Region {
                    item: shoulder
                }
            }

            HyprlandFocusGrab {
                active: win.open
                windows: [win].concat(ShellState.bars)
                onCleared: ShellState.sidebar = false
            }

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

            readonly property real fullH: content.implicitHeight + 20

            RectangularShadow {
                anchors.fill: sheet
                blur: 18
                color: Theme.light ? Qt.rgba(.08, .08, .08, .14) : Qt.rgba(.04, .04, .04, .45)
                topLeftRadius: sheet.topLeftRadius
                bottomLeftRadius: sheet.bottomLeftRadius
                opacity: sheet.height > 2 ? 1 : 0
            }

            Rectangle {
                id: sheet

                readonly property real r: 6 + 10 * Math.min(1, height / Math.max(1, win.fullH))

                anchors.right: parent.right
                y: win.atTop ? 0 : parent.height - height
                width: win.open ? 400 : 60
                height: win.open ? win.fullH : 0
                color: Theme.c.bg
                topLeftRadius: win.atTop ? 0 : r
                bottomLeftRadius: win.atTop ? r : 0
                clip: true

                Behavior on width { NumberAnimation { duration: win.open ? 400 : 200; easing.type: Easing.BezierSpline; easing.bezierCurve: win.open ? Theme.curves.dec : Theme.curves.acc } }
                Behavior on height { NumberAnimation { duration: win.open ? 400 : 200; easing.type: Easing.BezierSpline; easing.bezierCurve: win.open ? Theme.curves.dec : Theme.curves.acc } }

                Item {
                    anchors.right: parent.right
                    y: win.atTop ? 0 : parent.height - height
                    width: 400
                    height: win.fullH
                    focus: true
                    Keys.onEscapePressed: ShellState.sidebar = false

                    Column {
                        id: content

                        x: 10
                        y: 10
                        width: 380

                        Item {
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
                                    NumberAnimation { property: "opacity"; to: 0; duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.acc }
                                }
                                displaced: Transition {
                                    NumberAnimation { property: "y"; duration: 400; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.dec }
                                }

                                delegate: Card {
                                    required property string key
                                    readonly property var g: Notifs.groups.find(x => x.app === key) ?? null
                                    group: g ?? { app: key, items: [{ n: null, time: 0 }] }
                                    inList: true
                                    visible: g !== null
                                }
                            }

                            Rectangle {
                                y: list.y
                                width: parent.width
                                height: 36
                                opacity: list.contentY > 1 ? 1 : 0
                                Behavior on opacity { NumberAnimation { duration: 200 } }
                                gradient: Gradient {
                                    GradientStop { position: 0; color: Theme.c.bg }
                                    GradientStop { position: 1; color: Theme.alpha(Theme.c.bg, 0) }
                                }
                            }

                            Rectangle {
                                y: list.y + list.height - height
                                width: parent.width
                                height: 36
                                opacity: list.contentY + list.height < list.contentHeight - 1 ? 1 : 0
                                Behavior on opacity { NumberAnimation { duration: 200 } }
                                gradient: Gradient {
                                    GradientStop { position: 0; color: Theme.alpha(Theme.c.bg, 0) }
                                    GradientStop { position: 1; color: Theme.c.bg }
                                }
                            }
                        }

                        Item {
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
                                    Behavior on opacity { NumberAnimation { duration: 260; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.ease } }
                                }

                                Label {
                                    id: s1
                                    height: 44
                                    size: 14
                                    style: Text.Normal
                                    color: Theme.c.fg2
                                    textFormat: Text.StyledText
                                    opacity: slot.face === 1 ? 1 : 0
                                    Behavior on opacity { NumberAnimation { duration: 260; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.ease } }
                                }
                            }

                            Item {
                                anchors.right: bell.left
                                y: 4
                                width: clearText.implicitWidth + 24
                                height: 36
                                opacity: Notifs.list.length ? 1 : 0
                                enabled: Notifs.list.length > 0
                                Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.effects } }

                                Rectangle {
                                    anchors.fill: parent
                                    radius: 8
                                    color: Theme.c.p3
                                    opacity: clearHover.hovered ? 1 : 0
                                    Behavior on opacity { NumberAnimation { duration: 150 } }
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
                            topPadding: 2
                            spacing: 4

                            Toggle {
                                name: "Internet"
                                onIcon: Net.icon
                                offIcon: Net.icon
                                on: Net.online
                                status: Net.kind
                                onFlip: Net.setEnabled(!Net.online)
                                onHoveredChanged: win.hoverName = hovered ? "<font color=\"" + Theme.c.fg + "\">Internet</font>&nbsp;&nbsp;" + status : ""
                            }

                            Toggle {
                                name: "Bluetooth"
                                onIcon: "bluetooth"
                                offIcon: "bluetooth_disabled"
                                on: Bt.on
                                status: on ? "On" : "Off"
                                onFlip: Bt.setEnabled(!Bt.on)
                                onHoveredChanged: win.hoverName = hovered ? "<font color=\"" + Theme.c.fg + "\">Bluetooth</font>&nbsp;&nbsp;" + status : ""
                            }

                            Toggle {
                                name: "Keep awake"
                                onIcon: "coffee"
                                offIcon: "coffee"
                                on: KeepAwake.on
                                status: on ? (KeepAwake.until ? "Until " + Qt.formatTime(new Date(KeepAwake.until), "hh:mm") : "On") : "Off"
                                onFlip: KeepAwake.set(!KeepAwake.on, 0)
                                onHoveredChanged: win.hoverName = hovered ? "<font color=\"" + Theme.c.fg + "\">Keep awake</font>&nbsp;&nbsp;" + status : ""
                            }

                            Toggle {
                                name: "Microphone"
                                onIcon: "mic"
                                offIcon: "mic_off"
                                on: !(Audio.source?.audio?.muted ?? true)
                                status: on ? "On" : "Muted"
                                onFlip: if (Audio.source?.audio) Audio.source.audio.muted = on
                                onHoveredChanged: win.hoverName = hovered ? "<font color=\"" + Theme.c.fg + "\">Microphone</font>&nbsp;&nbsp;" + status : ""
                            }

                            Toggle {
                                name: "Sound"
                                onIcon: "volume_up"
                                offIcon: "volume_off"
                                on: !Audio.muted
                                status: on ? "On" : "Muted"
                                onFlip: if (Audio.sink?.audio) Audio.sink.audio.muted = on
                                onHoveredChanged: win.hoverName = hovered ? "<font color=\"" + Theme.c.fg + "\">Sound</font>&nbsp;&nbsp;" + status : ""
                            }

                            Toggle {
                                name: "Night light"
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
            }

            Shape {
                id: shoulder

                readonly property real s: sheet.r

                x: sheet.x - s
                y: win.atTop ? 0 : parent.height - s
                width: s
                height: s
                visible: sheet.height > 0
                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    fillColor: Theme.c.bg
                    strokeColor: "transparent"
                    startX: 0
                    startY: win.atTop ? 0 : shoulder.s
                    PathLine { x: shoulder.s; y: win.atTop ? 0 : shoulder.s }
                    PathLine { x: shoulder.s; y: win.atTop ? shoulder.s : 0 }
                    PathArc {
                        x: 0
                        y: win.atTop ? 0 : shoulder.s
                        radiusX: shoulder.s
                        radiusY: shoulder.s
                        direction: win.atTop ? PathArc.Counterclockwise : PathArc.Clockwise
                    }
                }
            }
        }
    }
}
