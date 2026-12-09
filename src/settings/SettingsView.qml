import QtQuick
import Quickshell
import qs.common
import qs.widgets
import "pages.js" as P

Rectangle {
    id: win

    property int cur: 0
    property string term: ""
    property string shownTerm: ""
    property int shownPage: 0
    readonly property bool narrow: width < 900
    readonly property var groups: P.results(shownTerm)

    function go(i: int): void {
        if (term) {
            find.text = "";
            term = "";
        }
        if (i === cur && !shownTerm)
            return;
        cur = i;
        swap();
    }

    function swap(): void {
        out.restart();
    }

    function search(t: string): void {
        const was = term;
        term = t.trim().toLowerCase();
        if (!term !== !was)
            swap();
        else if (term)
            fade.restart();
    }

    color: Look.c.bg

    SequentialAnimation {
        id: out
        NumberAnimation {
            target: page
            property: "opacity"
            to: 0
            duration: 100
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curves.acc
        }
        ScriptAction {
            script: {
                win.shownPage = win.cur;
                win.shownTerm = win.term;
                flick.contentY = 0;
                page.rise = 14;
            }
        }
        ParallelAnimation {
            NumberAnimation {
                target: page
                property: "opacity"
                to: 1
                duration: 220
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curves.ease
            }
            NumberAnimation {
                target: page
                property: "rise"
                to: 0
                duration: 400
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curves.dec
            }
        }
    }

    SequentialAnimation {
        id: fade
        NumberAnimation {
            target: page
            property: "opacity"
            to: 0
            duration: 120
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curves.effects
        }
        ScriptAction {
            script: win.shownTerm = win.term
        }
        NumberAnimation {
            target: page
            property: "opacity"
            to: 1
            duration: 160
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curves.effects
        }
    }

    Item {
        anchors.fill: parent
        focus: true

        Keys.onPressed: e => {
            const n = P.pages.length;
            if (e.modifiers & Qt.ControlModifier) {
                if (e.key === Qt.Key_Tab || e.key === Qt.Key_Backtab)
                    win.go(((win.cur + (e.key === Qt.Key_Backtab || (e.modifiers & Qt.ShiftModifier) ? -1 : 1)) % n + n) % n);
                else if (e.key === Qt.Key_PageDown)
                    win.go(Math.min(n - 1, win.cur + 1));
                else if (e.key === Qt.Key_PageUp)
                    win.go(Math.max(0, win.cur - 1));
                else if (e.key === Qt.Key_F) {
                    find.forceActiveFocus();
                    find.selectAll();
                } else
                    return;
                e.accepted = true;
            } else if (e.key === Qt.Key_Escape) {
                Qt.quit();
                e.accepted = true;
            }
        }

        Label {
            x: 26
            height: 64
            text: "Settings"
            size: 19
            weight: 580
            font.letterSpacing: -0.1
        }

        Rectangle {
            id: findBox
            anchors.right: parent.right
            anchors.rightMargin: 13
            y: 12
            width: 300
            height: 40
            radius: 12
            color: Look.c.p3
            border.width: find.activeFocus ? 1 : 0
            border.color: Look.c.ring

            Icon {
                x: 12
                anchors.verticalCenter: parent.verticalCenter
                name: "search"
                size: 20
                color: Look.c.fg3
            }

            TextInput {
                id: find
                x: 40
                width: parent.width - 40 - 14
                anchors.verticalCenter: parent.verticalCenter
                color: Look.c.fg
                selectionColor: Theme.alpha(Look.c.accent, 0.35)
                selectByMouse: true
                clip: true
                font.family: Theme.fontUi
                font.pointSize: 10.875
                font.variableAxes: ({ "wght": 410 })
                onTextEdited: win.search(text)
                Keys.onEscapePressed: {
                    if (text) {
                        text = "";
                        win.search("");
                    } else
                        focus = false;
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: !find.text
                    font.family: Theme.fontUi
                    font.pointSize: 10.875
                    renderType: Text.NativeRendering
                    color: Look.c.fg3
                    text: "Search settings"
                }
            }
        }

        Item {
            id: rail
            x: 8
            y: 64 + 2
            width: win.narrow ? 48 : 176
            height: parent.height - 64 - 8

            Behavior on width {
                NumberAnimation {
                    duration: 450
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Look.spatial
                }
            }

            Rectangle {
                id: hl
                width: parent.width
                height: 40
                radius: 12
                y: win.cur * 42
                color: Theme.light ? "#f6f3f3" : Look.c.p4
                border.width: Theme.light ? 1 : 0
                border.color: Qt.rgba(21 / 255, 21 / 255, 21 / 255, 0.06)
                opacity: win.term ? 0 : 1

                Behavior on y {
                    NumberAnimation {
                        duration: 500
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Look.spatial
                    }
                }
                Behavior on opacity {
                    NumberAnimation {
                        duration: 200
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Theme.curves.ease
                    }
                }
            }

            Column {
                width: parent.width
                spacing: 2

                Repeater {
                    model: P.pages

                    Item {
                        id: navItem
                        required property var modelData
                        required property int index
                        readonly property bool on: win.cur === index && !win.term
                        width: rail.width
                        height: 40
                        clip: true

                        Row {
                            x: 14
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: win.narrow ? 0 : 12

                            Icon {
                                anchors.verticalCenter: parent.verticalCenter
                                name: navItem.modelData.icon
                                size: 20
                                fill: navItem.on ? 1 : 0
                                color: nl.color
                            }

                            Label {
                                id: nl
                                anchors.verticalCenter: parent.verticalCenter
                                size: 14
                                text: navItem.modelData.name
                                opacity: win.narrow ? 0 : 1
                                color: navItem.on || navHover.hovered ? Look.c.fg : Look.c.fg2
                                Behavior on color {
                                    ColorAnimation {
                                        duration: 200
                                    }
                                }
                                Behavior on opacity {
                                    NumberAnimation {
                                        duration: 200
                                    }
                                }
                            }
                        }

                        HoverHandler {
                            id: navHover
                            cursorShape: Qt.PointingHandCursor
                        }

                        TapHandler {
                            onTapped: win.go(navItem.index)
                        }
                    }
                }
            }
        }

        Rectangle {
            id: panel
            x: rail.x + rail.width + 8
            y: 64
            width: parent.width - x - 8
            height: parent.height - 64 - 8
            radius: 12
            color: Look.c.p2
            border.width: Theme.light ? 1 : 0
            border.color: Qt.rgba(21 / 255, 21 / 255, 21 / 255, 0.05)
            clip: true

            Flickable {
                id: flick
                anchors.fill: parent
                contentHeight: page.height + 34 + 48
                boundsBehavior: Flickable.StopAtBounds
                clip: true

                Column {
                    id: page
                    property real rise: 0
                    x: (flick.width - width) / 2
                    y: 34 + rise
                    width: Math.min(640, flick.width - 48)

                    Loader {
                        width: parent.width
                        sourceComponent: win.shownTerm ? results : P.pages[win.shownPage].about ? about : pageView
                    }
                }
            }
        }
    }

    component Head: Column {
        property string title
        property string sub
        width: parent?.width ?? 0
        spacing: 6

        Label {
            text: parent.title
            size: 26
            weight: 560
            font.letterSpacing: -0.13
            height: 30
        }

        Label {
            text: parent.sub
            height: 19
            size: 14
            color: Look.c.fg3
        }
    }

    component Section: Column {
        id: sec
        property string title
        property string icon
        property string where: ""
        property var rows: []
        property string term: ""
        width: parent?.width ?? 0
        topPadding: 30
        spacing: 10

        Row {
            x: 2
            spacing: 10
            height: 20

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                name: sec.icon
                size: 20
                color: Look.c.fg2
            }

            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: sec.title
                size: 15
                weight: 560
            }

            Label {
                anchors.verticalCenter: parent.verticalCenter
                visible: sec.where !== ""
                leftPadding: 2
                text: "in " + sec.where
                size: 13
                color: Look.c.fg3
            }
        }

        Rectangle {
            width: parent.width
            height: rowsCol.height
            radius: 14
            color: Look.c.card

            Column {
                id: rowsCol
                width: parent.width

                Repeater {
                    model: sec.rows

                    SetRow {
                        required property var modelData
                        required property int index
                        row: modelData
                        first: index === 0
                        term: sec.term
                    }
                }
            }
        }
    }

    Component {
        id: pageView

        Column {
            readonly property var p: P.pages[win.shownPage]

            Head {
                title: parent.p.name
                sub: parent.p.sub
            }

            Repeater {
                model: parent.p.secs

                Section {
                    required property var modelData
                    title: modelData.title
                    icon: modelData.icon
                    rows: modelData.rows
                }
            }
        }
    }

    Component {
        id: results

        Column {
            Head {
                visible: win.groups.length > 0
                readonly property int n: P.count(win.groups)
                title: n + (n === 1 ? " setting" : " settings")
                sub: "Wow, that search worked?"
            }

            Repeater {
                model: win.groups

                Section {
                    required property var modelData
                    title: modelData.title
                    icon: modelData.icon
                    where: modelData.page
                    rows: modelData.rows
                    term: win.shownTerm
                }
            }

            Column {
                visible: win.groups.length === 0
                width: parent.width
                topPadding: 80
                spacing: 6

                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "Nothing matches “" + find.text.trim() + "”"
                    size: 17
                    weight: 560
                }

                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "Try a word like battery, lock or wallpaper."
                    size: 14
                    color: Look.c.fg3
                }
            }
        }
    }

    Component {
        id: about

        About {}
    }
}
