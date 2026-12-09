import QtQuick
import Quickshell.Widgets
import qs.common
import qs.widgets

Item {
    id: root

    property string glyph
    property string image
    property bool locked
    property string name
    property string note
    property bool checked
    property bool isSwitch
    property bool busy
    property bool away
    default property alias extra: tail.data

    signal picked
    signal context(real x, real y)

    width: parent?.width ?? 380
    implicitHeight: Math.max(44, nameLabel.implicitHeight + (lined ? line.implicitHeight : 0) + 10)

    component Tint: ColorAnimation {
        duration: 200
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.curves.ease
    }

    component Fx: NumberAnimation {
        duration: 280
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.curves.effects
    }

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: Theme.c.p2
        opacity: hover.hovered ? 1 : 0
    }

    readonly property color tone: hover.hovered || checked ? Theme.c.fg : Theme.c.fg2

    Item {
        x: 14
        width: 20
        height: root.height

        Icon {
            visible: root.image === ""
            anchors.centerIn: parent
            name: root.glyph
            size: root.glyph === "wifi" || root.glyph === "lan" ? 17 : 20
            style: Text.Normal
            color: root.tone
            Behavior on color { Tint {} }
        }

        IconImage {
            visible: root.image !== ""
            anchors.centerIn: parent
            implicitSize: 20
            source: root.image
        }

        Rectangle {
            visible: root.locked
            x: 10
            y: parent.height / 2 - 1
            width: 14
            height: 14
            radius: 7
            color: hover.hovered ? Theme.c.p2 : Theme.c.bg
            Behavior on color { Tint {} }

            Icon {
                anchors.centerIn: parent
                name: "lock"
                size: 11
                fill: 1
                style: Text.Normal
                color: Theme.c.fg2
            }
        }
    }

    property string shownNote: ""
    property bool lined: false
    property bool ready: false

    Component.onCompleted: {
        shownNote = note;
        lined = note !== "";
        line.opacity = lined ? 1 : 0;
        ready = true;
    }

    onNoteChanged: {
        if (!ready)
            return;
        if (note !== "" && !lined) {
            lineOut.stop();
            lineSwap.stop();
            shownNote = note;
            lined = true;
            lineIn.restart();
        } else if (note === "") {
            if (!lined)
                return;
            lineIn.stop();
            lineSwap.stop();
            lined = false;
            lineOut.restart();
        } else if (note !== shownNote) {
            if (!lineSwap.running)
                lineSwap.restart();
        }
    }

    NumberAnimation {
        id: lineIn
        target: line
        property: "opacity"
        to: 1
        duration: 220
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.curves.effects
    }

    NumberAnimation {
        id: lineOut
        target: line
        property: "opacity"
        to: 0
        duration: 120
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.curves.acc
        onStopped: if (!root.lined) root.shownNote = ""
    }

    SequentialAnimation {
        id: lineSwap
        NumberAnimation {
            target: line
            property: "opacity"
            to: 0
            duration: 110
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curves.acc
        }
        ScriptAction {
            script: root.shownNote = root.note
        }
        NumberAnimation {
            target: line
            property: "opacity"
            to: 1
            duration: 200
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curves.effects
        }
    }

    Item {
        id: words

        readonly property real block: root.lined ? nameLabel.implicitHeight + line.implicitHeight : nameLabel.implicitHeight

        x: 46
        width: root.width - 102
        height: root.height
        opacity: root.away ? 0 : 1
        Behavior on opacity {
            NumberAnimation {
                duration: 120
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curves.effects
            }
        }

        Item {
            y: Math.round((root.height - words.block) / 2)
            width: parent.width
            height: nameLabel.implicitHeight + line.implicitHeight
            layer.enabled: glide.running
            layer.smooth: true

            Behavior on y {
                enabled: root.ready
                NumberAnimation {
                    id: glide
                    duration: 260
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.curves.effects
                }
            }

            Label {
                id: nameLabel
                width: parent.width
                size: 14
                style: Text.Normal
                elide: Text.ElideRight
                text: root.name
                color: root.tone
                Behavior on color { Tint {} }
            }

            Label {
                id: line
                y: nameLabel.implicitHeight
                width: parent.width
                size: 12
                style: Text.Normal
                elide: Text.ElideRight
                text: root.shownNote
                color: root.busy ? Theme.c.fg2 : Theme.c.fg3
                Behavior on color { Tint {} }
            }
        }
    }

    Item {
        id: tail
        anchors.fill: parent
    }

    Rectangle {
        x: root.width - 8 - 18 - 3.5
        anchors.verticalCenter: parent.verticalCenter
        width: 7
        height: 7
        radius: 3.5
        color: root.isSwitch && !root.checked ? Theme.c.dotEmpty : Theme.c.accent
        opacity: root.checked || root.isSwitch ? 1 : 0
        scale: root.checked || root.isSwitch ? 1 : .6
        Behavior on opacity { Fx {} }
        Behavior on scale { Fx {} }
        Behavior on color { ColorAnimation { duration: 280 } }
    }

    HoverHandler {
        id: hover
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onTapped: (p, button) => button === Qt.RightButton ? root.context(p.position.x, p.position.y) : root.picked()
    }
}
