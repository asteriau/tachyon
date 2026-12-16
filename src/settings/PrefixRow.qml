import QtQuick
import qs.common
import qs.widgets
import "pages.js" as P

Item {
    id: root

    required property var row
    property string term: ""
    readonly property string key: Config.options.prefixes[row.k]

    function save(typed: string): void {
        const v = P.prefixValue(typed, key);
        input.text = v;
        if (v !== key) {
            const next = Object.assign({}, Config.options.prefixes);
            next[row.k] = v;
            Config.set("prefixes", next);
        }
    }

    width: parent?.width ?? 0
    height: 44

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: Look.c.el2
        opacity: hover.hovered ? 1 : 0
        Behavior on opacity {
            NumberAnimation {
                duration: 200
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curves.ease
            }
        }
    }

    Icon {
        x: 12
        width: 20
        anchors.verticalCenter: parent.verticalCenter
        name: root.row.icon
        size: 20
        color: Look.c.fg2
    }

    Label {
        x: 44
        anchors.verticalCenter: parent.verticalCenter
        size: 14
        text: root.row.label

        Mark {
            term: root.term
        }
        color: Look.c.fg
    }

    Rectangle {
        anchors.right: parent.right
        anchors.rightMargin: 8 + 2
        anchors.verticalCenter: parent.verticalCenter
        width: 34
        height: 28
        radius: 7
        color: hover.hovered && !input.activeFocus ? Look.c.el3 : Look.c.el2
        border.width: input.activeFocus ? 1.5 : 0
        border.color: Look.c.accent
        Behavior on color {
            ColorAnimation {
                duration: 200
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curves.ease
            }
        }

        Rectangle {
            visible: !input.activeFocus
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width - 2 * parent.radius
            height: 2
            color: Look.c.p3
        }

        TextInput {
            id: input

            InputCast {}

            anchors.fill: parent
            horizontalAlignment: TextInput.AlignHCenter
            verticalAlignment: TextInput.AlignVCenter
            text: root.key
            color: Look.c.fg
            selectionColor: Theme.alpha(Look.c.accent, 0.35)
            cursorVisible: activeFocus
            font.family: Theme.fontMono
            font.pixelSize: 14
            font.weight: 500
            onTextEdited: if (text.length > 1)
                text = text.charAt(text.length - 1)
            onEditingFinished: root.save(text)
            onActiveFocusChanged: if (activeFocus)
                selectAll()
            Keys.onEscapePressed: {
                text = root.key;
                focus = false;
            }
        }
    }

    Connections {
        target: root
        function onKeyChanged() {
            if (!input.activeFocus)
                input.text = root.key;
        }
    }

    HoverHandler {
        id: hover
        cursorShape: Qt.IBeamCursor
    }

    TapHandler {
        onTapped: input.forceActiveFocus()
    }
}
