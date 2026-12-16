import QtQuick

// Put inside a TextInput or TextField to give its text a shadow. A hidden twin of
// what the input shows (its text, masked text or placeholder) casts it, so the
// cursor, selection and background don't.
Item {
    id: root

    readonly property TextInput of: parent
    readonly property bool hint: of.displayText === "" && (of.placeholderText ?? "") !== ""

    anchors.fill: parent
    z: -0.5

    Item {
        id: view
        anchors.fill: parent
        visible: false
        clip: true

        Text {
            // Start where the input's first character is drawn, scroll included.
            // positionToRectangle() leaves out padding; cursorRectangle has it.
            readonly property point at: {
                const o = root.of;
                o.displayText;
                o.width;
                const c = o.cursorRectangle;
                const p = o.positionToRectangle(o.cursorPosition);
                const s = o.positionToRectangle(0);
                return Qt.point(s.x + c.x - p.x, s.y + c.y - p.y);
            }

            x: at.x
            y: at.y
            width: root.hint ? root.of.width - root.of.leftPadding - root.of.rightPadding : implicitWidth
            elide: root.hint ? Text.ElideRight : Text.ElideNone
            color: "black"
            text: root.hint ? root.of.placeholderText : root.of.displayText
            font: root.of.font
            renderType: root.of.renderType
        }
    }

    Cast {
        source: view
        size: root.of.font.pixelSize > 0 ? root.of.font.pixelSize : root.of.font.pointSize * 4 / 3
        ink: root.hint ? root.of.placeholderTextColor : root.of.color
    }
}
