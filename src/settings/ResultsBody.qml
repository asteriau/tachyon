import QtQuick
import qs.common
import qs.widgets
import "pages.js" as P

Flickable {
    id: root

    readonly property bool isResults: true
    property real rise: 0
    property string title: ""
    property string next: ""

    function label(n: int): string {
        return n ? n + (n === 1 ? " setting" : " settings") : "Search";
    }

    function build(t: string): void {
        res.sync(t, false);
        title = label(res.count);
    }

    function update(t: string): void {
        if (t === res.term && !refade.running)
            return;
        if (!res.count || !P.results(t).length || refade.running) {
            next = t;
            refade.restart();
            return;
        }
        res.sync(t, true);
        if (label(res.count) !== title)
            retitle.restart();
    }

    contentWidth: width
    contentHeight: Math.max(height, col.height + 58)
    boundsBehavior: Flickable.StopAtBounds
    transform: Translate {
        y: root.rise
    }

    SequentialAnimation {
        id: refade
        NumberAnimation {
            target: col
            property: "opacity"
            to: 0
            duration: 120
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curves.effects
        }
        ScriptAction {
            script: root.build(root.next)
        }
        NumberAnimation {
            target: col
            property: "opacity"
            to: 1
            duration: 160
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curves.effects
        }
    }

    SequentialAnimation {
        id: retitle
        NumberAnimation {
            target: head
            property: "opacity"
            to: 0
            duration: 110
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curves.exit
        }
        ScriptAction {
            script: root.title = root.label(res.count)
        }
        NumberAnimation {
            target: head
            property: "opacity"
            to: 1
            duration: 220
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curves.effects
        }
    }

    Column {
        id: col
        x: 28
        y: 18
        width: Math.min(600, root.width - 68)

        Label {
            id: head
            x: 14
            height: 52
            size: 20
            weight: 560
            text: root.title
            color: Look.c.fg
        }

        Results {
            id: res
            visible: count > 0
        }

        Column {
            visible: res.count === 0
            width: parent.width
            topPadding: 90
            spacing: 6

            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                size: 17
                weight: 560
                textFormat: Text.PlainText
                text: "Nothing matches “" + res.term + "”"
                color: Look.c.fg
            }

            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                size: 14
                text: "Try a word like battery, lock or wallpaper."
                color: Look.c.fg3
            }
        }
    }
}
