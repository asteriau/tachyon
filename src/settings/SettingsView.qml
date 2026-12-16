import QtQuick
import Quickshell
import qs.common
import qs.widgets
import "pages.js" as P

Rectangle {
    id: win

    property int cur: 0
    property string term: ""
    property Item shown: null
    property bool pend: false
    property bool swapping: false
    property bool quiet: false

    function go(i: int): void {
        if (i === cur && shown && !shown.isResults)
            return;
        cur = i;
        show(pageBody.createObject(pane, { index: i }));
    }

    function pick(i: int): void {
        quiet = true;
        ft.stop();
        pend = false;
        if (out.running) {
            out.stop();
            swapping = false;
        }
        term = "";
        find.text = "";
        quiet = false;
        go(i);
    }

    function filter(s: string): void {
        if (quiet)
            return;
        const was = !!term;
        const nq = s.trim();
        if (!was && !nq)
            return;
        term = nq;
        if (was !== !!nq || pend) {
            pend = true;
            ft.restart();
            return;
        }
        if (swapping)
            return;
        ft.restart();
    }

    function swapMode(): void {
        if (!shown)
            return;
        swapping = true;
        ft.stop();
        out.target = shown;
        out.restart();
    }

    function arrive(): void {
        swapping = false;
        const old = shown;
        let next;
        if (term) {
            next = resultsBody.createObject(pane);
            next.build(term);
        } else
            next = pageBody.createObject(pane, { index: cur });
        next.opacity = 0;
        shown = next;
        old.destroy();
        inn.target = next;
        rise.target = next;
        inn.restart();
    }

    function show(next: Item): void {
        const old = shown;
        shown = next;
        if (old) {
            old.enabled = false;
            leave.createObject(win, { target: old }).start();
        }
        enter.createObject(win, { target: next }).start();
    }

    color: Look.c.bg
    focus: true
    Component.onCompleted: go(0)

    Keys.onPressed: e => {
        const n = P.pages.length;
        if (e.modifiers & Qt.ControlModifier) {
            if (e.key === Qt.Key_Tab || e.key === Qt.Key_Backtab)
                win.pick(((win.cur + (e.key === Qt.Key_Backtab || (e.modifiers & Qt.ShiftModifier) ? -1 : 1)) % n + n) % n);
            else if (e.key === Qt.Key_PageDown)
                win.pick(Math.min(n - 1, win.cur + 1));
            else if (e.key === Qt.Key_PageUp)
                win.pick(Math.max(0, win.cur - 1));
            else if (e.key === Qt.Key_F) {
                find.forceActiveFocus();
                find.selectAll();
            } else
                return;
            e.accepted = true;
        } else if (e.key === Qt.Key_Escape) {
            if (find.text)
                find.text = "";
            else
                Qt.quit();
            e.accepted = true;
        } else if (P.typable(e.text) && !(e.modifiers & Qt.AltModifier)) {
            find.forceActiveFocus();
            find.insert(find.cursorPosition, e.text);
            e.accepted = true;
        }
    }

    Connections {
        target: win.Window.window
        function onActiveFocusItemChanged() {
            const w = win.Window.window;
            if (w && (!w.activeFocusItem || w.activeFocusItem === w.contentItem))
                win.forceActiveFocus();
        }
    }

    Component {
        id: pageBody
        PageBody {
            anchors.fill: parent
        }
    }

    Timer {
        id: ft
        interval: 90
        onTriggered: {
            if (win.pend) {
                win.pend = false;
                win.swapMode();
            } else if (win.shown && win.shown.isResults)
                win.shown.update(win.term);
        }
    }

    NumberAnimation {
        id: out
        property: "opacity"
        to: 0
        duration: 100
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.curves.acc
        onFinished: win.arrive()
    }

    ParallelAnimation {
        id: inn
        property Item target
        NumberAnimation {
            target: inn.target
            property: "opacity"
            from: 0
            to: 1
            duration: 220
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curves.ease
        }
        NumberAnimation {
            id: rise
            property: "rise"
            from: 14
            to: 0
            duration: 400
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curves.dec
        }
    }

    Component {
        id: resultsBody
        ResultsBody {
            anchors.fill: parent
        }
    }

    Component {
        id: enter
        ParallelAnimation {
            id: a
            property Item target
            onFinished: destroy()
            NumberAnimation {
                target: a.target
                property: "opacity"
                from: 0
                to: 1
                duration: 200
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curves.effects
            }
            NumberAnimation {
                target: a.target
                property: "rise"
                from: 8
                to: 0
                duration: 400
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curves.dec
            }
        }
    }

    Component {
        id: leave
        ParallelAnimation {
            id: b
            property Item target
            onFinished: {
                target.destroy();
                destroy();
            }
            NumberAnimation {
                target: b.target
                property: "opacity"
                to: 0
                duration: 200
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curves.effects
            }
            NumberAnimation {
                target: b.target
                property: "rise"
                to: 8
                duration: 400
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curves.dec
            }
        }
    }

    Item {
        id: side
        width: 232
        height: parent.height

        Rectangle {
            id: findBox
            x: 14
            y: 18
            width: parent.width - 14
            height: 38
            radius: 8
            color: Look.c.p3
            border.width: find.activeFocus ? 1 : 0
            border.color: Theme.alpha(Look.c.accent, 0.6)

            Icon {
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                name: "search"
                size: 18
                color: Look.c.fg3
            }

            Icon {
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                visible: find.text !== ""
                name: "close"
                size: 16
                color: clearHover.hovered ? Look.c.fg : Look.c.fg3

                HoverHandler {
                    id: clearHover
                    cursorShape: Qt.PointingHandCursor
                }

                TapHandler {
                    onTapped: find.text = ""
                }
            }

            TextInput {
                id: find

                InputCast {}

                x: 36
                width: parent.width - 66
                height: parent.height
                verticalAlignment: TextInput.AlignVCenter
                color: Look.c.fg
                selectionColor: Theme.alpha(Look.c.accent, 0.35)
                selectByMouse: true
                clip: true
                font.family: Theme.fontUi
                font.pixelSize: 14
                onTextChanged: win.filter(text)
                Keys.onEscapePressed: {
                    if (text)
                        text = "";
                    else
                        win.forceActiveFocus();
                }

                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: !find.text
                    size: 14
                    color: Look.c.fg3
                    text: "Search"
                }
            }
        }

        Column {
            x: 14
            anchors.top: findBox.bottom
            anchors.topMargin: 12
            width: parent.width - 14
            spacing: 2

            Repeater {
                model: P.pages

                Item {
                    id: topic
                    required property var modelData
                    required property int index
                    readonly property bool current: win.cur === index && !win.term
                    width: parent.width
                    height: 36

                    Rectangle {
                        anchors.fill: parent
                        radius: 8
                        color: topic.current ? Look.c.p3 : hover.hovered ? Look.c.p2 : Theme.alpha(Look.c.p2, 0)
                        Behavior on color {
                            ColorAnimation {
                                duration: 200
                                easing.type: Easing.BezierSpline
                                easing.bezierCurve: Theme.curves.ease
                            }
                        }
                    }

                    Icon {
                        x: 12
                        anchors.verticalCenter: parent.verticalCenter
                        name: topic.modelData.icon
                        size: 20
                        fill: topic.current ? 1 : 0
                        color: topic.current || hover.hovered ? Look.c.fg : Look.c.fg2
                    }

                    Label {
                        x: 44
                        anchors.verticalCenter: parent.verticalCenter
                        size: 14
                        text: topic.modelData.name
                        color: topic.current || hover.hovered ? Look.c.fg : Look.c.fg2
                        Behavior on color {
                            ColorAnimation {
                                duration: 200
                                easing.type: Easing.BezierSpline
                                easing.bezierCurve: Theme.curves.ease
                            }
                        }
                    }

                    HoverHandler {
                        id: hover
                        cursorShape: Qt.PointingHandCursor
                    }

                    TapHandler {
                        onTapped: win.pick(topic.index)
                    }
                }
            }
        }
    }

    Item {
        id: pane
        x: side.width
        width: parent.width - x
        height: parent.height
        clip: true
    }
}
