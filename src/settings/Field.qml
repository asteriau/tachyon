import QtQuick
import qs.common
import qs.widgets

Rectangle {
    id: root

    property string value
    property string placeholder
    signal edited(string v)

    width: 250
    height: 30
    radius: 6
    color: Look.c.p3
    border.width: input.activeFocus ? 1 : 0
    border.color: Theme.alpha(Look.c.fg2, 0.47)

    onValueChanged: if (!input.activeFocus)
        input.text = value

    Timer {
        id: debounce
        interval: 400
        onTriggered: root.edited(input.text)
    }

    TextInput {
        id: input

        InputCast {}

        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        verticalAlignment: TextInput.AlignVCenter
        text: root.value
        color: Look.c.fg
        selectionColor: Theme.alpha(Look.c.accent, 0.35)
        selectByMouse: true
        clip: true
        font.family: Theme.fontUi
        font.pixelSize: 14
        onTextEdited: debounce.restart()
        onEditingFinished: {
            debounce.stop();
            if (text !== root.value)
                root.edited(text);
        }
        Keys.onEscapePressed: focus = false

        Label {
            anchors.verticalCenter: parent.verticalCenter
            visible: !input.text
            size: 14
            color: Look.c.fg3
            text: root.placeholder
        }
    }
}
