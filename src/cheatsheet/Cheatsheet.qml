import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import qs.common
import qs.core
import qs.services
import qs.widgets
import "cheat.js" as C

Scope {
    id: root

    property var cats: []
    property bool lingering: false

    Process {
        id: read
        command: ["hyprctl", "binds", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.cats = C.group(JSON.parse(text));
                } catch (e) {
                    root.cats = [];
                }
            }
        }
    }

    Connections {
        target: ShellState
        function onCheatsheetChanged() {
            if (ShellState.cheatsheet) {
                root.lingering = true;
                read.running = true;
            } else {
                gone.restart();
            }
        }
    }

    Timer {
        id: gone
        interval: 200
        onTriggered: root.lingering = ShellState.cheatsheet
    }

    LazyLoader {
        active: ShellState.cheatsheet || root.lingering

        PanelWindow {
            id: win

            property bool shown: false
            property string q: ""
            readonly property var spatial: [.38, 1.21, .22, 1, 1, 1]
            readonly property real sw: screen?.width ?? 1920
            readonly property real sh: screen?.height ?? 1080

            screen: Screens.list.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Screens.list[0]
            anchors.left: true
            anchors.right: true
            anchors.top: true
            anchors.bottom: true
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.namespace: "tachyon-cheatsheet"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: ShellState.cheatsheet ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

            mask: Region {
                item: sheet
            }

            HyprlandFocusGrab {
                active: ShellState.cheatsheet
                windows: [win]
                onCleared: ShellState.cheatsheet = false
            }

            function prime(): void {
                field.text = ShellState.cheatQuery;
                win.q = field.text;
                sheet.instant = true;
                settle.restart();
                field.forceActiveFocus();
            }

            Component.onCompleted: {
                prime();
                shown = Qt.binding(() => ShellState.cheatsheet);
            }

            Connections {
                target: ShellState
                function onCheatsheetChanged() {
                    if (ShellState.cheatsheet)
                        win.prime();
                }
                function onCheatQueryChanged() {
                    if (ShellState.cheatsheet && ShellState.cheatQuery)
                        field.text = ShellState.cheatQuery;
                }
            }

            FontMetrics {
                id: fmKey
                font.family: Theme.fontUi
                font.pointSize: 9.375
                font.weight: 450
            }

            FontMetrics {
                id: fmTop
                font.family: Theme.fontUi
                font.pointSize: 9.375
                font.weight: 600
            }

            FontMetrics {
                id: fmDesc
                font.family: Theme.fontUi
                font.pixelSize: 14
                font.weight: 410
            }

            FontMetrics {
                id: fmHead
                font.family: Theme.fontUi
                font.pixelSize: 16
                font.weight: 560
            }

            Item {
                anchors.centerIn: parent
                width: sheet.width + 96
                height: sheet.height + 96
                opacity: win.shown ? 1 : 0
                scale: win.shown ? 1 : 0.92

                Behavior on opacity {
                    NumberAnimation {
                        duration: 200
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Theme.curves.effects
                    }
                }

                Behavior on scale {
                    NumberAnimation {
                        duration: win.shown ? 400 : 200
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: win.shown ? Theme.curves.dec : Theme.curves.acc
                    }
                }

                Slab {
                    id: sheet

                    property bool instant: true
                    readonly property var cards: root.cats.map(c => {
                        let kw = 0, dw = 0;
                        for (const r of c.rows) {
                            let w = 24;
                            r.keys.forEach((k, i) => w += (i === r.keys.length - 1 ? fmTop : fmKey).advanceWidth(k) + (i ? 12 + fmKey.advanceWidth("+") : 0));
                            kw = Math.max(kw, Math.ceil(w));
                            dw = Math.max(dw, Math.ceil(fmDesc.advanceWidth(r.d)));
                        }
                        const n = c.rows.filter(r => C.matches(win.q, c.cat, r)).length;
                        return { kw: kw, natural: Math.max(32 + kw + 16 + dw, 32 + 30 + Math.ceil(fmHead.advanceWidth(c.cat))), n: n, h: n ? 32 + 36 + n * 30 : 0 };
                    })
                    readonly property real cw: Math.max(0, ...cards.map(c => c.natural)) + 1
                    readonly property int cols: Math.max(1, Math.floor((win.sw * 0.95 - 48 + 16) / (cw + 16)))
                    readonly property var packed: C.pack(cards.map(c => c.h), cw, 16, cols)
                    readonly property bool empty: !cards.some(c => c.n > 0)
                    readonly property real bodyH: empty ? 160 : Math.min(win.sh * 0.82 - 42 - 16, packed.h)

                    x: 48
                    y: 48
                    width: Math.min(Math.max(packed.w, 520) + 48, win.sw * 0.95)
                    height: 42 + 16 + bodyH + 48
                    radius: 22
                    clipContent: true

                    Timer {
                        id: settle
                        interval: 300
                        onTriggered: sheet.instant = false
                    }

                    Behavior on width {
                        enabled: !sheet.instant
                        NumberAnimation {
                            duration: 500
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: win.spatial
                        }
                    }

                    Behavior on height {
                        enabled: !sheet.instant
                        NumberAnimation {
                            duration: 500
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: win.spatial
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                    }

                    Item {
                        id: top
                        x: 24
                        y: 24
                        width: sheet.width - 48
                        height: 42

                        Row {
                            x: 4
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 10

                            Icon {
                                anchors.verticalCenter: parent.verticalCenter
                                name: ""
                                size: 22
                                color: Theme.c.fg2
                            }

                            Label {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "Keybinds"
                                size: 18
                                weight: 560
                            }
                        }

                        Rectangle {
                            anchors.right: parent.right
                            width: 400
                            height: 42
                            radius: 14
                            color: Theme.c.card

                            Icon {
                                x: 14
                                anchors.verticalCenter: parent.verticalCenter
                                name: ""
                                size: 20
                                color: Theme.c.fg2
                            }

                            TextInput {
                                id: field

                                InputCast {}

                                x: 44
                                width: parent.width - 44 - 44
                                anchors.verticalCenter: parent.verticalCenter
                                color: Theme.c.fg
                                selectionColor: Theme.alpha(Theme.c.accent, 0.35)
                                font.family: Theme.fontUi
                                font.pixelSize: 14
                                font.variableAxes: ({ "wght": 410 })
                                clip: true
                                focus: true
                                cursorDelegate: Rectangle {
                                    width: 1.5
                                    color: Theme.c.accent
                                }
                                onTextChanged: win.q = text
                                Keys.onEscapePressed: {
                                    if (text)
                                        text = "";
                                    else
                                        ShellState.cheatsheet = false;
                                }

                                Label {
                                    anchors.verticalCenter: parent.verticalCenter
                                    visible: !field.text
                                    size: 14
                                    color: Theme.c.fg3
                                    text: "Search keybinds"
                                }
                            }

                            Rectangle {
                                anchors.right: parent.right
                                anchors.rightMargin: 8
                                anchors.verticalCenter: parent.verticalCenter
                                width: 28
                                height: 28
                                radius: 14
                                color: clrHover.hovered ? Theme.c.p4 : "transparent"
                                opacity: field.text ? 1 : 0
                                Behavior on opacity {
                                    NumberAnimation {
                                        duration: 200
                                        easing.type: Easing.BezierSpline
                                        easing.bezierCurve: Theme.curves.effects
                                    }
                                }

                                Icon {
                                    anchors.centerIn: parent
                                    name: ""
                                    size: 18
                                    color: clrHover.hovered ? Theme.c.fg : Theme.c.fg3
                                }

                                HoverHandler {
                                    id: clrHover
                                    cursorShape: Qt.PointingHandCursor
                                }

                                TapHandler {
                                    enabled: field.text !== ""
                                    onTapped: {
                                        field.text = "";
                                        field.forceActiveFocus();
                                    }
                                }
                            }
                        }
                    }

                    Flickable {
                        id: body
                        x: 24
                        y: 24 + 42 + 16
                        width: sheet.width - 48
                        height: sheet.bodyH
                        contentWidth: sheet.packed.w
                        contentHeight: sheet.packed.h
                        clip: true
                        interactive: contentHeight > height
                        boundsBehavior: Flickable.StopAtBounds

                        Behavior on height {
                            enabled: !sheet.instant
                            NumberAnimation {
                                duration: 500
                                easing.type: Easing.BezierSpline
                                easing.bezierCurve: win.spatial
                            }
                        }

                        Repeater {
                            model: root.cats

                            Rectangle {
                                id: card
                                required property var modelData
                                required property int index
                                readonly property var info: sheet.cards[index] ?? { kw: 0, n: 0 }
                                readonly property var at: sheet.packed.pos[index]
                                readonly property bool on: at !== null && at !== undefined
                                property bool wasOn: false

                                width: sheet.cw
                                height: rows.y + rows.height + 16
                                radius: 14
                                color: Theme.c.card
                                opacity: on && !fading ? 1 : 0
                                property bool fading: false

                                Behavior on opacity {
                                    NumberAnimation {
                                        duration: card.fading ? 120 : 200
                                        easing.type: Easing.BezierSpline
                                        easing.bezierCurve: Theme.curves.effects
                                    }
                                }

                                function place(): void {
                                    const a = at;
                                    if (!a) {
                                        wasOn = false;
                                        return;
                                    }
                                    if (!wasOn || sheet.instant || (x === a.x && y === a.y)) {
                                        hop.stop();
                                        fading = false;
                                        x = a.x;
                                        y = a.y;
                                        wasOn = true;
                                        return;
                                    }
                                    fading = true;
                                    hop.restart();
                                }

                                onAtChanged: place()
                                Component.onCompleted: place()

                                Timer {
                                    id: hop
                                    interval: 130
                                    onTriggered: {
                                        const a = card.at;
                                        if (a) {
                                            card.x = a.x;
                                            card.y = a.y;
                                        }
                                        card.fading = false;
                                    }
                                }

                                Row {
                                    x: 16
                                    y: 16
                                    height: 28
                                    spacing: 8

                                    Icon {
                                        anchors.verticalCenter: parent.verticalCenter
                                        name: card.modelData.icon
                                        size: 22
                                        color: Theme.c.fg2
                                    }

                                    Label {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: card.modelData.cat
                                        size: 16
                                        weight: 560
                                    }
                                }

                                Column {
                                    id: rows
                                    x: 16
                                    y: 16 + 36
                                    width: parent.width - 32

                                    Repeater {
                                        model: card.modelData.rows

                                        Item {
                                            id: row
                                            required property var modelData
                                            readonly property bool hit: C.matches(win.q, card.modelData.cat, modelData)
                                            width: rows.width
                                            height: hit ? 30 : 0
                                            clip: true
                                            opacity: hit ? 1 : 0

                                            Behavior on height {
                                                enabled: !sheet.instant
                                                NumberAnimation {
                                                    duration: 500
                                                    easing.type: Easing.BezierSpline
                                                    easing.bezierCurve: win.spatial
                                                }
                                            }

                                            Behavior on opacity {
                                                enabled: !sheet.instant
                                                NumberAnimation {
                                                    duration: 200
                                                    easing.type: Easing.BezierSpline
                                                    easing.bezierCurve: Theme.curves.effects
                                                }
                                            }

                                            Rectangle {
                                                anchors.verticalCenter: parent.verticalCenter
                                                y: 2
                                                width: keys.implicitWidth + 24
                                                height: 26
                                                radius: 13
                                                color: Theme.light ? "#cfcaca" : "#262626"

                                                Row {
                                                    id: keys
                                                    anchors.centerIn: parent
                                                    spacing: 6

                                                    Repeater {
                                                        model: row.modelData.keys

                                                        Row {
                                                            id: key
                                                            required property string modelData
                                                            required property int index
                                                            readonly property bool last: index === row.modelData.keys.length - 1
                                                            spacing: 6

                                                            Text {
                                                                visible: key.index > 0
                                                                text: "+"
                                                                color: Theme.alpha(Theme.c.fg2, 0.6)
                                                                font.family: Theme.fontUi
                                                                font.pointSize: 9.375
                                                                renderType: Text.NativeRendering

                                                                TextCast {}
                                                            }

                                                            Text {
                                                                text: key.modelData
                                                                color: key.last ? Theme.c.fg : Theme.alpha(Theme.c.fg, 0.72)
                                                                font.family: Theme.fontUi
                                                                font.pointSize: 9.375
                                                                font.variableAxes: ({ "wght": key.last ? 600 : 450 })
                                                                renderType: Text.NativeRendering

                                                                TextCast {}
                                                            }
                                                        }
                                                    }
                                                }
                                            }

                                            Text {
                                                x: card.info.kw + 16
                                                anchors.verticalCenter: parent.verticalCenter
                                                textFormat: Text.StyledText
                                                text: {
                                                    const d = row.modelData.d;
                                                    const esc = s => s.replace(/&/g, "&amp;").replace(/</g, "&lt;");
                                                    const t = win.q.trim().toLowerCase();
                                                    const i = t ? d.toLowerCase().indexOf(t) : -1;
                                                    if (i < 0)
                                                        return esc(d);
                                                    return esc(d.slice(0, i)) + "<font color=\"" + Theme.c.accent + "\">" + esc(d.slice(i, i + t.length)) + "</font>" + esc(d.slice(i + t.length));
                                                }
                                                color: Theme.c.fg
                                                font.family: Theme.fontUi
                                                font.pixelSize: 14
                                                font.variableAxes: ({ "wght": 410 })
                                                renderType: Text.NativeRendering

                                                TextCast {}
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    Column {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: body.y + (sheet.bodyH - height) / 2
                        spacing: 8
                        opacity: sheet.empty && root.cats.length ? 1 : 0
                        Behavior on opacity {
                            NumberAnimation {
                                duration: 200
                                easing.type: Easing.BezierSpline
                                easing.bezierCurve: Theme.curves.effects
                            }
                        }

                        Icon {
                            anchors.horizontalCenter: parent.horizontalCenter
                            name: ""
                            size: 30
                            color: Theme.c.fg3
                        }

                        Label {
                            anchors.horizontalCenter: parent.horizontalCenter
                            size: 14
                            color: Theme.c.fg2
                            text: "No keybinds match “" + win.q.trim() + "”"
                        }
                    }
                }
            }
        }
    }
}
