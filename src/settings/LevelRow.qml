import QtQuick
import qs.common
import qs.widgets
import "pages.js" as P

Item {
    id: root

    required property var row
    property string term: ""
    readonly property var o: Config.options
    readonly property var scale: P.scales[row.k]
    readonly property real value: o[row.k]
    readonly property int step: P.stepOf(row.k, value)
    readonly property bool never: P.isNever(row.k, value)
    readonly property bool off: !P.depOn(row.dep, o)
    readonly property color ink: never ? Look.c.fg3 : Look.c.accent

    function pick(i: int): void {
        const n = Math.max(0, Math.min(scale.length - 1, i));
        if (scale[n] !== value)
            Config.set(row.k, scale[n]);
    }

    width: parent?.width ?? 0
    height: Math.max(44, words.implicitHeight + 11)
    opacity: off ? 0.35 : 1
    enabled: !off

    component Move: NumberAnimation {
        duration: 250
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.curves.dec
    }

    component Fx: ColorAnimation {
        duration: 250
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.curves.effects
    }

    Behavior on opacity {
        NumberAnimation {
            duration: 250
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curves.ease
        }
    }

    Icon {
        visible: !!root.row.icon
        x: 12
        anchors.verticalCenter: parent.verticalCenter
        name: root.row.icon ?? ""
        size: 20
        color: Look.c.fg2
    }

    Column {
        id: words
        x: root.row.icon || (root.row.dep && !root.term) ? 44 : 12
        width: 196 - x
        anchors.verticalCenter: parent.verticalCenter
        spacing: 1

        Label {
            width: parent.width
            size: 14
            wrapMode: Text.Wrap
            text: root.row.label

            Mark {
                term: root.term
            }
            color: Look.c.fg
        }

        Label {
            width: parent.width
            visible: text !== ""
            size: 12
            wrapMode: Text.Wrap
            text: root.row.desc ?? ""

            Mark {
                term: root.term
                on: root.row.label.toLowerCase().indexOf(root.term.trim().toLowerCase()) < 0
            }
            color: Look.c.fg3
        }
    }

    Item {
        id: range

        readonly property real v: root.scale.length > 1 ? root.step / (root.scale.length - 1) : 0
        property bool keyed

        x: 208
        width: root.width - x - 44 - 64 - 12
        anchors.verticalCenter: parent.verticalCenter
        height: 24
        activeFocusOnTab: true
        Keys.onPressed: e => {
            if (e.key === Qt.Key_Right || e.key === Qt.Key_Up)
                root.pick(root.step + 1);
            else if (e.key === Qt.Key_Left || e.key === Qt.Key_Down)
                root.pick(root.step - 1);
            else if (e.key === Qt.Key_Home)
                root.pick(0);
            else if (e.key === Qt.Key_End)
                root.pick(root.scale.length - 1);
            else
                return;
            keyed = true;
            e.accepted = true;
        }
        onActiveFocusChanged: if (!activeFocus)
            keyed = false

        Rectangle {
            anchors.fill: parent
            anchors.margins: -4
            radius: 6
            color: "transparent"
            border.width: 2
            border.color: Look.c.accent
            visible: range.activeFocus && (range.keyed || range.focusReason === Qt.TabFocusReason || range.focusReason === Qt.BacktabFocusReason)
        }

        Rectangle {
            y: 10
            width: Math.max(0, (range.width - 4) * range.v - 4)
            height: 4
            radius: 2
            color: root.ink
            Behavior on width { Move {} }
            Behavior on color { Fx {} }
        }

        Rectangle {
            x: (range.width - 4) * range.v
            y: 4
            width: 4
            height: 16
            radius: 2
            color: root.ink
            Behavior on x { Move {} }
            Behavior on color { Fx {} }
        }

        Rectangle {
            x: range.width - width
            y: 10
            width: Math.max(0, (range.width - 4) * (1 - range.v) - 4)
            height: 4
            radius: 2
            color: Theme.alpha(root.ink, root.never ? .22 : .2)
            Behavior on width { Move {} }
            Behavior on color { Fx {} }
        }

        MouseArea {
            anchors.fill: parent
            anchors.margins: -10
            cursorShape: Qt.PointingHandCursor
            preventStealing: true
            function at(x: real): int {
                const f = Math.max(0, Math.min(1, (x - 12) / (range.width - 4)));
                return Math.round(f * (root.scale.length - 1));
            }
            onPressed: e => {
                range.keyed = false;
                range.forceActiveFocus(Qt.MouseFocusReason);
                root.pick(at(e.x));
            }
            onPositionChanged: e => {
                if (pressed)
                    root.pick(at(e.x));
            }
        }
    }

    Label {
        x: root.width - 44 - 64
        width: 64
        anchors.verticalCenter: parent.verticalCenter
        horizontalAlignment: Text.AlignRight
        size: 14
        text: P.valueText(root.row.k, root.value)
        color: Look.c.fg
    }
}
