import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import qs.common
import qs.core
import qs.services
import qs.widgets
import "launcher.js" as L

Scope {
    id: root

    property bool loaded: false

    Timer {
        running: true
        interval: 800
        onTriggered: root.loaded = true
    }
    property string toast: ""
    property string pending: ""

    function say(msg: string): void {
        ShellState.launcher = false;
        if (!msg)
            return;
        toastOff.stop();
        toastShown = false;
        pending = msg;
        toastIn.restart();
    }

    property bool toastShown: false

    Timer {
        id: toastIn
        interval: 220
        onTriggered: {
            root.toast = root.pending;
            root.toastShown = true;
            toastOff.restart();
        }
    }

    Timer {
        id: toastOff
        interval: 1400
        onTriggered: root.toastShown = false
    }

    Timer {
        interval: 220
        running: !root.toastShown && root.toast !== ""
        onTriggered: root.toast = ""
    }

    Connections {
        target: ShellState
        function onLauncherChanged() {
            if (ShellState.launcher) {
                root.loaded = true;
            }
        }
    }

    LazyLoader {
        active: root.toast !== ""

        PanelWindow {
            screen: Screens.list.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Screens.list[0]
            anchors.bottom: Config.options.barPos !== "top"
            anchors.top: Config.options.barPos === "top"
            margins.bottom: 38 + 14
            margins.top: 38 + 14
            exclusionMode: ExclusionMode.Ignore
            implicitWidth: tip.implicitWidth + 28
            implicitHeight: tip.implicitHeight + 16
            color: "transparent"
            mask: Region {}
            WlrLayershell.namespace: "tachyon-toast"
            WlrLayershell.layer: WlrLayer.Overlay

            Rectangle {
                anchors.fill: parent
                radius: 8
                color: Theme.c.p3
                opacity: root.toastShown ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.ease } }

                Label {
                    id: tip
                    anchors.centerIn: parent
                    size: 14
                    text: root.toast
                }
            }
        }
    }

    LazyLoader {
        active: root.loaded

        Sheet {
            id: win

            property string tab: ShellState.launcherTab
            property string query: ""
            readonly property var r: L.route(query, tab, Config.options.prefixes)
            property var items: []
            property string kind: "list"
            property int sel: 0
            property bool glide: false
            property string calcExpr: ""
            property string calcValue: ""
            property bool calcStale: false
            property var emoji: []
            readonly property string term: Quickshell.env("TERMINAL") || "foot"
            readonly property string termName: term.split("/").pop()
            readonly property string mode: ({ actions: "Actions", emoji: "Emoji", maths: "Maths", run: "Run", web: "Web" })[r.mode] ?? ""
            readonly property string glyph: ({ clip: "content_paste", actions: "bolt", emoji: "mood", maths: "calculate", run: "terminal", web: "language" })[r.mode] ?? (kind === "calc" ? "calculate" : "search")

            name: "launcher"
            centered: true
            want: ShellState.launcher
            source: "launcher"
            shutW: 220
            sheetWidth: 560
            fullH: body.implicitHeight
            growMs: 350
            growCurve: Theme.curves.ease
            keys: WlrKeyboardFocus.Exclusive
            onDismissed: ShellState.launcher = false

            Component.onCompleted: {
                query = ShellState.launcherQuery;
                if (tab === "clip")
                    clips.refresh();
                compute();
            }
            onTabChanged: {
                if (tab === "clip")
                    clips.refresh();
                Qt.callLater(compute);
            }
            onQueryChanged: Qt.callLater(compute)
            onOpenChanged: if (open) field.forceActiveFocus()

            Connections {
                target: ShellState
                function onLauncherChanged() {
                    if (ShellState.launcher) {
                        win.query = ShellState.launcherQuery;
                        if (win.tab === "clip")
                            clips.refresh();
                        Qt.callLater(win.compute);
                    }
                }
                function onLauncherQueryChanged() {
                    if (ShellState.launcher)
                        win.query = ShellState.launcherQuery;
                }
            }

            Connections {
                target: DesktopEntries.applications
                function onValuesChanged() {
                    if (win.r.mode === "apps")
                        Qt.callLater(win.compute);
                }
            }

            Clips {
                id: clips
                onItemsChanged: if (win.r.mode === "clip") win.compute()
            }

            FileView {
                path: win.r.mode === "emoji" || win.emoji.length ? Qt.resolvedUrl("emoji.tsv").toString().replace("file://", "") : ""
                onLoaded: {
                    win.emoji = text().split("\n").filter(l => l).map(l => {
                        const t = l.indexOf("\t");
                        return { e: l.slice(0, t), n: l.slice(t + 1) };
                    });
                    Qt.callLater(win.compute);
                }
            }

            Process {
                id: qalc
                property string asked: ""
                stdout: StdioCollector {
                    onStreamFinished: {
                        const v = text.trim().split("\n").pop();
                        if (qalc.asked !== win.calcExpr)
                            return;
                        if (v && !/error|warning/i.test(v)) {
                            win.calcValue = v;
                            win.calcStale = false;
                        } else {
                            win.calcStale = true;
                        }
                    }
                }
            }

            function styled(text: string, hit: var): string {
                const esc = c => c === "&" ? "&amp;" : c === "<" ? "&lt;" : c === ">" ? "&gt;" : c;
                if (!hit || !hit.length)
                    return [...text].map(esc).join("");
                return [...text].map((c, i) => hit.indexOf(i) !== -1 ? "<font color=\"" + Theme.c.fg + "\">" + esc(c) + "</font>" : esc(c)).join("");
            }

            function match(q: string, text: string): var {
                return Config.options.typo ? L.forgiving(q, text) : L.fuzzy(q, text);
            }

            function actions(): var {
                const light = Config.options.theme === "light";
                return [
                    { n: light ? "Dark mode" : "Light mode", ic: light ? "dark_mode" : "light_mode", run: () => Config.set("theme", light ? "dark" : "light") },
                    { n: "Screenshot a region", ic: "screenshot", run: () => { ShellState.regionMode = "copy"; ShellState.toggle("region"); } },
                    { n: "Pick a colour", ic: "colorize", run: () => Quickshell.execDetached(["hyprpicker", "-a"]) },
                    { n: "Reload the shell", ic: "refresh", run: () => Quickshell.reload(false) },
                    { n: "Lock", ic: "lock", run: () => Session.lock() },
                    { n: "Log out", ic: "logout", run: () => Session.logout() },
                    { n: "Restart", ic: "restart_alt", run: () => Session.reboot() },
                    { n: "Power off", ic: "power_settings_new", run: () => Session.poweroff() }
                ];
            }

            function run(cmd: string): void {
                Quickshell.execDetached([term, "-e", "sh", "-c", cmd + "; exec \"${SHELL:-sh}\""]);
                root.say("Running in " + termName);
            }

            function web(q: string): void {
                Quickshell.execDetached(["xdg-open", Config.options.webUrl + encodeURIComponent(q)]);
                root.say("Searching the web");
            }

            function copyText(t: string, msg: string): void {
                Quickshell.execDetached(["wl-copy", "--", t]);
                root.say(msg);
            }

            function calc(expr: string): void {
                kind = "calc";
                calcExpr = expr;
                if (L.unfinished(expr)) {
                    calcStale = true;
                    items = calcValue ? [{ k: "calc", act: () => copyText(calcValue, "Copied " + calcValue) }] : [];
                    return;
                }
                qalc.running = false;
                qalc.asked = expr;
                qalc.command = ["qalc", "-t", "--", expr];
                qalc.running = true;
                items = [{ k: "calc", act: () => copyText(calcValue, "Copied " + calcValue) }];
            }

            function compute(): void {
                if (!r)
                    return;
                const m = r.mode, q = r.rest, out = [];
                glide = false;
                if (m !== "maths" && !(m === "apps" && L.mathsish(q))) {
                    calcValue = "";
                    calcStale = false;
                }
                kind = "list";
                if (m === "maths") {
                    calc(q);
                    sel = 0;
                    return;
                }
                if (m === "run") {
                    if (q)
                        out.push({ k: "run", nm: styled(q), ic: "terminal", meta: "in " + termName, go: "Run", act: () => run(q) });
                } else if (m === "web") {
                    if (q)
                        out.push({ k: "web", nm: styled("Search the web for “" + q + "”"), ic: "language", go: "Search", act: () => web(q) });
                } else if (m === "actions") {
                    actions().map((a, i) => ({ a: a, i: i, f: q ? match(q, a.n) : { score: 0, hit: null } })).filter(x => x.f).sort((x, y) => q ? y.f.score - x.f.score || x.i - y.i : x.i - y.i).forEach(x => out.push({ k: "x:" + x.a.n, nm: styled(x.a.n, x.f.hit), ic: x.a.ic, go: "Do", act: () => {
                                ShellState.launcher = false;
                                x.a.run();
                            } }));
                } else if (m === "emoji") {
                    kind = "grid";
                    emoji.filter(x => !q || L.fuzzy(q, x.n)).forEach(x => out.push({ e: x.e, n: x.n, act: () => copyText(x.e, "Copied " + x.e) }));
                } else if (m === "clip") {
                    clips.items.map(c => ({ c: c, f: q ? match(q, c.text) : { score: 0, hit: null } })).filter(x => x.f).forEach(x => {
                        const c = x.c, sw = c.image ? "" : L.colour(c.text);
                        const one = c.text.replace(/\s+/g, " ");
                        out.push({
                            k: "c:" + c.id,
                            nm: c.image ? "Image" : styled(one, x.f.hit),
                            full: c.text,
                            meta: c.image ? c.image.w + "×" + c.image.h : "",
                            ic: L.isLink(c.text) ? "link" : "content_paste",
                            swatch: sw,
                            clip: c.image ? c.id : "",
                            go: "Copy",
                            open: c.image || sw ? "media" : one.length > 46 || c.text.indexOf("\n") !== -1 ? "txt" : "",
                            act: () => {
                                clips.copy(c.id);
                                root.say("Copied");
                            }
                        });
                    });
                } else if (q) {
                    if (L.mathsish(q)) {
                        calc(q);
                        sel = 0;
                        return;
                    }
                    const lq = q.toLowerCase();
                    DesktopEntries.applications.values.filter(a => !a.noDisplay).map(a => {
                        const f = match(q, a.name);
                        const w = !f && [a.genericName, a.comment].concat(a.keywords).join(";").toLowerCase().split(/[;\s,]+/).some(x => x && x.startsWith(lq));
                        return { a: a, f: f, sc: f ? f.score : w ? -2 : null };
                    }).filter(x => x.sc !== null).sort((x, y) => y.sc - x.sc).forEach(x => out.push({
                                k: "a:" + x.a.id,
                                nm: styled(x.a.name, x.f && x.f.hit),
                                meta: x.a.genericName || "",
                                img: Quickshell.iconPath(x.a.icon, true),
                                ic: "apps",
                                go: "Open",
                                act: () => {
                                    x.a.execute();
                                    root.say("Opening " + x.a.name);
                                }
                            }));
                    if (out.length < 3) {
                        out.push({ k: "web", nm: styled("Search the web for “" + q + "”"), ic: "language", go: "Search", act: () => web(q) });
                        out.push({ k: "run", nm: styled(q), meta: "Run in " + termName, ic: "terminal", go: "Run", act: () => run(q) });
                    }
                }
                items = out;
                sel = 0;
            }

            function pick(i: int, smooth: bool): void {
                if (i === sel || i < 0 || i >= items.length)
                    return;
                glide = smooth && kind === "list";
                sel = i;
                if (kind === "grid")
                    grid.positionViewAtIndex(i, GridView.Contain);
                else
                    list.positionViewAtIndex(i, ListView.Contain);
            }

            function act(): void {
                const it = items[sel];
                if (it)
                    it.act();
            }

            Column {
                id: body

                x: 8
                y: parent.height - height
                width: 544
                topPadding: 8
                bottomPadding: 4

                Label {
                    visible: win.kind === "grid" && win.items.length > 0
                    x: 10
                    height: 22
                    size: 12
                    color: Theme.c.fg3
                    verticalAlignment: Text.AlignVCenter
                    text: win.items[win.sel]?.n ?? ""
                }

                GridView {
                    id: grid

                    visible: win.kind === "grid" && count > 0
                    width: parent.width
                    height: visible ? Math.min(Math.ceil(count / 10), 4) * 48 + 4 : 0
                    cellWidth: width / 10
                    cellHeight: 48
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    model: win.kind === "grid" ? win.items : []
                    currentIndex: win.sel

                    delegate: Item {
                        id: cell

                        required property var modelData
                        required property int index

                        width: grid.cellWidth
                        height: 48

                        Rectangle {
                            anchors.fill: parent
                            radius: 8
                            color: cell.index === win.sel ? Theme.c.p3 : Theme.c.p2
                            visible: cell.index === win.sel || cellHover.hovered
                        }

                        Text {
                            anchors.centerIn: parent
                            text: cell.modelData.e ?? ""
                            font.family: "Noto Color Emoji"
                            font.pixelSize: 24

                            TextCast {}
                        }

                        HoverHandler {
                            id: cellHover
                            onHoveredChanged: if (hovered) win.pick(cell.index, false)
                        }

                        TapHandler {
                            onTapped: {
                                win.sel = cell.index;
                                win.act();
                            }
                        }
                    }
                }

                Item {
                    id: calcView

                    visible: win.kind === "calc"
                    width: parent.width
                    height: visible ? 8 + 16 + 41 + 12 : 0

                    property string shown: win.calcValue
                    property real lift: 0

                    onShownChanged: if (shown && !win.calcStale) bump.restart()

                    ParallelAnimation {
                        id: bump
                        NumberAnimation { target: valueLabel; property: "opacity"; from: .45; to: 1; duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.ease }
                        NumberAnimation { target: calcView; property: "lift"; from: 3; to: 0; duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.ease }
                    }

                    Label {
                        x: 46
                        y: 8
                        width: parent.width - 46 - 12 - 60
                        height: 16
                        size: 12
                        color: Theme.c.fg3
                        elide: Text.ElideRight
                        text: win.calcExpr
                    }

                    Label {
                        id: valueLabel
                        x: 46
                        y: 24 + calcView.lift
                        width: parent.width - 46 - 12
                        height: 41
                        size: 34
                        weight: 560
                        elide: Text.ElideRight
                        text: win.calcValue || "…"
                        color: win.calcStale || !win.calcValue ? Theme.c.fg3 : Theme.c.fg
                        Behavior on color { ColorAnimation { duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.ease } }
                    }

                    Label {
                        visible: win.calcValue !== ""
                        anchors.right: parent.right
                        anchors.rightMargin: 12
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 16
                        size: 12
                        color: Theme.c.fg3
                        text: "Copy"
                    }

                    TapHandler {
                        onTapped: win.act()
                    }
                }

                ListView {
                    id: list

                    readonly property real cap: 44 * 7 + (currentItem ? currentItem.height - 44 : 0)

                    visible: win.kind === "list" && count > 0
                    width: parent.width
                    height: visible ? Math.min((count - 1) * 44 + (currentItem ? currentItem.height : 44), cap) : 0
                    verticalLayoutDirection: ListView.BottomToTop
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    model: win.kind === "list" ? win.items : []
                    currentIndex: win.sel
                    highlightFollowsCurrentItem: true
                    highlightMoveVelocity: -1
                    highlightResizeVelocity: -1
                    highlightMoveDuration: win.glide ? 100 : 0
                    highlightResizeDuration: win.glide ? 100 : 0
                    highlight: Rectangle {
                        radius: 8
                        color: Theme.c.p3
                    }

                    delegate: Item {
                        id: row

                        required property var modelData
                        required property int index
                        readonly property bool chosen: index === win.sel
                        readonly property bool opened: chosen && win.r.mode === "clip" && (modelData.open ?? "") !== ""

                        Component.onCompleted: if (modelData.clip) clips.thumb(modelData.clip)
                        onHeightChanged: Qt.callLater(list.forceLayout)

                        width: list.width
                        height: opened ? Math.max(44, line.height) + preview.height : 44

                        Rectangle {
                            anchors.fill: parent
                            radius: 8
                            color: Theme.c.p2
                            visible: rowHover.hovered && !row.chosen
                        }

                        Item {
                            id: line

                            width: parent.width
                            height: row.opened && row.modelData.open === "txt" ? Math.max(44, fullText.implicitHeight + 24) : 44

                            Item {
                                id: icon
                                x: 10
                                y: row.opened ? 10 : (44 - height) / 2
                                width: row.modelData.clip ? 36 : 24
                                height: 24

                                AppIcon {
                                    visible: (row.modelData.img ?? "") !== ""
                                    anchors.fill: parent
                                    source: row.modelData.img ?? ""
                                }

                                Icon {
                                    visible: !row.modelData.img && !row.modelData.swatch && !row.modelData.clip
                                    anchors.centerIn: parent
                                    name: row.modelData.ic ?? ""
                                    size: 20
                                    color: Theme.c.fg2
                                }

                                Rectangle {
                                    visible: (row.modelData.swatch ?? "") !== ""
                                    anchors.centerIn: parent
                                    width: 14
                                    height: 14
                                    radius: 4
                                    color: row.modelData.swatch || "transparent"
                                    border.width: 1
                                    border.color: Qt.rgba(1, 1, 1, .12)
                                }

                                ClippingRectangle {
                                    visible: (row.modelData.clip ?? "") !== ""
                                    anchors.fill: parent
                                    radius: 4
                                    color: Theme.c.p3

                                    Image {
                                        anchors.fill: parent
                                        source: row.modelData.clip ? clips.thumbs[row.modelData.clip] ?? "" : ""
                                        sourceSize: Qt.size(72, 48)
                                        fillMode: Image.PreserveAspectCrop
                                        asynchronous: true
                                    }
                                }
                            }

                            Item {
                                id: words

                                readonly property real room: width - goLabel.implicitWidth - 12

                                visible: !(row.opened && row.modelData.open === "txt")
                                x: icon.x + icon.width + 12
                                width: parent.width - x - 12
                                height: 44

                                Label {
                                    id: nameLabel
                                    width: Math.min(implicitWidth, words.room)
                                    height: 44
                                    textFormat: Text.StyledText
                                    elide: Text.ElideRight
                                    color: row.chosen ? Theme.c.fg : Theme.c.fg2
                                    text: row.modelData.nm ?? ""
                                }

                                Label {
                                    x: nameLabel.width + 12
                                    width: Math.max(0, words.room - x)
                                    height: 44
                                    size: 12
                                    color: Theme.c.fg3
                                    elide: Text.ElideRight
                                    text: row.modelData.meta ?? ""
                                }

                                Label {
                                    id: goLabel
                                    anchors.right: parent.right
                                    height: 44
                                    size: 12
                                    color: Theme.c.fg3
                                    opacity: row.chosen ? 1 : 0
                                    text: row.modelData.go ?? ""
                                }
                            }

                            Label {
                                id: fullText
                                visible: row.opened && row.modelData.open === "txt"
                                x: icon.x + icon.width + 12
                                y: 12
                                width: parent.width - x - 12 - goWord.implicitWidth - 12
                                wrapMode: Text.WrapAnywhere
                                maximumLineCount: 5
                                elide: Text.ElideRight
                                text: row.modelData.full ?? ""
                            }

                            Label {
                                id: goWord
                                visible: fullText.visible
                                anchors.right: parent.right
                                anchors.rightMargin: 12
                                y: 14
                                size: 12
                                color: Theme.c.fg3
                                text: row.modelData.go ?? ""
                            }
                        }

                        Item {
                            id: preview

                            y: line.height
                            x: 46
                            width: parent.width - 46 - 12
                            height: row.opened && row.modelData.open === "media" ? content.height + 12 : 0
                            visible: height > 0
                            clip: true

                            Behavior on height {
                                NumberAnimation {
                                    duration: 350
                                    easing.type: Easing.BezierSpline
                                    easing.bezierCurve: Theme.curves.ease
                                }
                            }

                            Column {
                                id: content
                                width: parent.width
                                spacing: 8
                                opacity: row.opened ? 1 : 0

                                Behavior on opacity {
                                    NumberAnimation {
                                        duration: 220
                                        easing.type: Easing.BezierSpline
                                        easing.bezierCurve: Theme.curves.effects
                                    }
                                }

                                ClippingRectangle {
                                    readonly property real ratio: big.implicitWidth > 0 ? big.implicitHeight / big.implicitWidth : 0.5625
                                    visible: (row.modelData.clip ?? "") !== ""
                                    height: visible ? Math.min(280, parent.width * ratio) : 0
                                    width: Math.min(parent.width, height / ratio)
                                    radius: 6
                                    color: Theme.c.p3

                                    Image {
                                        id: big
                                        anchors.fill: parent
                                        source: (row.opened || preview.height > 0) && row.modelData.clip ? clips.thumbs[row.modelData.clip] ?? "" : ""
                                        sourceSize.width: 1000
                                        fillMode: Image.PreserveAspectFit
                                        mipmap: true
                                        asynchronous: true
                                    }
                                }

                                Rectangle {
                                    visible: (row.modelData.swatch ?? "") !== ""
                                    width: parent.width
                                    height: visible ? 44 : 0
                                    radius: 6
                                    color: row.modelData.swatch || "transparent"
                                    border.width: 1
                                    border.color: Qt.rgba(1, 1, 1, .1)
                                }

                                Label {
                                    visible: (row.modelData.swatch ?? "") !== ""
                                    size: 12
                                    color: Theme.c.fg2
                                    text: row.modelData.swatch ? row.modelData.swatch + ", " + L.rgb(row.modelData.swatch) : ""
                                }
                            }
                        }

                        HoverHandler {
                            id: rowHover
                            cursorShape: Qt.PointingHandCursor
                            onHoveredChanged: if (hovered && win.r.mode !== "clip") win.pick(row.index, true)
                        }

                        TapHandler {
                            onTapped: {
                                win.sel = row.index;
                                win.act();
                            }
                        }
                    }
                }

                Item {
                    width: parent.width
                    height: 44

                    Icon {
                        x: 10
                        width: 24
                        height: 44
                        name: win.glyph
                        size: 20
                        color: Theme.c.fg2
                    }

                    TextInput {
                        id: field

                        InputCast {}

                        x: 46
                        width: parent.width - x - 6 - tail.width - 12
                        height: 44
                        verticalAlignment: TextInput.AlignVCenter
                        color: Theme.c.fg
                        selectionColor: Theme.alpha(Theme.c.accent, .35)
                        selectedTextColor: Theme.c.fg
                        font.family: Theme.fontUi
                        font.pixelSize: 15
                        font.variableAxes: ({ "wght": 410, "opsz": 15 })
                        clip: true
                        focus: true
                        text: win.query
                        onTextEdited: win.query = text
                        cursorDelegate: Rectangle {
                            width: 2
                            color: Theme.c.accent
                            visible: field.cursorVisible
                        }

                        Label {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: field.text === ""
                            color: Theme.c.fg3
                            text: win.tab === "clip" ? "Search the clipboard" : "Search, calculate or run"
                        }

                        Keys.onPressed: e => {
                            const n = win.items.length;
                            if (e.key === Qt.Key_Escape) {
                                ShellState.launcher = false;
                            } else if (e.key === Qt.Key_Tab || e.key === Qt.Key_Backtab) {
                                if (win.r.mode !== "apps" && win.r.mode !== "clip")
                                    win.query = "";
                                ShellState.launcherTab = win.tab === "apps" ? "clip" : "apps";
                            } else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) {
                                win.act();
                            } else if (win.kind === "grid" && [Qt.Key_Left, Qt.Key_Right, Qt.Key_Up, Qt.Key_Down].indexOf(e.key) !== -1 && n) {
                                const step = ({ [Qt.Key_Left]: -1, [Qt.Key_Right]: 1, [Qt.Key_Up]: -10, [Qt.Key_Down]: 10 })[e.key];
                                win.pick(Math.max(0, Math.min(n - 1, win.sel + step)), false);
                            } else if ((e.key === Qt.Key_Up || e.key === Qt.Key_Down) && n) {
                                win.pick(Math.max(0, Math.min(n - 1, win.sel + (e.key === Qt.Key_Up ? 1 : -1))), true);
                            } else {
                                return;
                            }
                            e.accepted = true;
                        }
                    }

                    Item {
                        id: tail
                        anchors.right: parent.right
                        anchors.rightMargin: 6
                        width: win.mode ? modeLabel.implicitWidth + 20 : tabs.implicitWidth
                        height: 44

                        Label {
                            id: modeLabel
                            visible: win.mode !== ""
                            x: 10
                            height: 44
                            size: 14
                            color: Theme.c.fg2
                            text: win.mode
                        }

                        Row {
                            id: tabs
                            visible: win.mode === ""
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 2

                            Repeater {
                                model: [["apps", "Apps"], ["clip", "Clipboard"]]

                                Item {
                                    id: tabButton

                                    required property var modelData
                                    readonly property bool on: win.tab === modelData[0]

                                    width: tabText.implicitWidth + 20
                                    height: 30

                                    Rectangle {
                                        anchors.fill: parent
                                        radius: 6
                                        color: Theme.c.p3
                                        visible: tabButton.on
                                    }

                                    Label {
                                        id: tabText
                                        anchors.centerIn: parent
                                        size: 14
                                        color: tabButton.on ? Theme.c.fg : tabHover.hovered ? Theme.c.fg2 : Theme.c.fg3
                                        text: tabButton.modelData[1]
                                    }

                                    HoverHandler {
                                        id: tabHover
                                        cursorShape: Qt.PointingHandCursor
                                    }

                                    TapHandler {
                                        onTapped: {
                                            if (win.r.mode !== "apps" && win.r.mode !== "clip")
                                                win.query = "";
                                            ShellState.launcherTab = tabButton.modelData[0];
                                            field.forceActiveFocus();
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
