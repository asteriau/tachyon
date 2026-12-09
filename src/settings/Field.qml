import QtQuick
import qs.common
import qs.widgets

Rectangle {
    id: root

    property string value
    property string placeholder
    property bool short: false
    signal edited(string v)

    width: 260
    height: short ? 32 : 36
    radius: 10
    color: Look.c.ctl
    border.width: input.activeFocus ? 1.5 : 0
    border.color: Look.c.accent

    onValueChanged: if (!input.activeFocus) input.text = value

    Timer {
        id: debounce
        interval: 400
        onTriggered: root.edited(input.text)
    }

    TextInput {
        id: input
        anchors.fill: parent
        anchors.leftMargin: root.short ? 0 : 12
        anchors.rightMargin: root.short ? 0 : 12
        verticalAlignment: TextInput.AlignVCenter
        horizontalAlignment: root.short ? TextInput.AlignHCenter : TextInput.AlignLeft
        text: root.value
        color: Look.c.fg
        selectionColor: Theme.alpha(Look.c.accent, 0.35)
        selectByMouse: true
        clip: true
        font.family: Theme.fontUi
        font.pixelSize: 14
        font.variableAxes: ({ "wght": root.short ? 450 : 410 })
        onTextEdited: debounce.restart()
        onEditingFinished: {
            debounce.stop();
            if (text !== root.value)
                root.edited(text);
        }
        Keys.onEscapePressed: focus = false

        Label {
            anchors.verticalCenter: parent.verticalCenter
            visible: !input.text && !root.short
            size: 14
            color: Look.c.fg3
            text: root.placeholder
        }
    }
}
