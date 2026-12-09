import QtQuick
import QtQuick.Controls.Basic
import qs.common
import qs.services

Column {
    width: parent?.width ?? 380

    Level {
        glyph: "bedtime"
        name: "Warmth"
        canMute: false
        value: Config.options.nightWarmth / 100
        valueWidth: 58
        valueText: Math.round(Night.temperature / 100) * 100 + " K"
        onMoved: v => Config.set("nightWarmth", Math.round(v * 100))
    }

    Caption {
        text: "Turns on"
    }

    Choice {
        glyph: "schedule"
        name: "Sunset to sunrise"
        note: "Automatic"
        checked: Config.options.nightAuto
        onPicked: Config.set("nightAuto", true)
    }

    Choice {
        glyph: "timer"
        name: "Set times"
        checked: !Config.options.nightAuto
        onPicked: Config.set("nightAuto", false)

        Row {
            anchors.right: parent.right
            anchors.rightMargin: 38
            anchors.verticalCenter: parent.verticalCenter
            spacing: 7
            opacity: Config.options.nightAuto ? .35 : 1
            enabled: !Config.options.nightAuto
            Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curves.effects } }

            TimeField {
                key: "nightFrom"
            }

            Text {
                height: 30
                verticalAlignment: Text.AlignVCenter
                text: "to"
                color: Theme.c.fg3
                font.family: Theme.fontUi
                font.pixelSize: 12
            }

            TimeField {
                key: "nightTo"
            }
        }
    }

    Choice {
        glyph: "light_mode"
        name: "Soften bright flashes"
        note: "Dims sudden white screens"
        isSwitch: true
        checked: Config.options.flash
        onPicked: Config.set("flash", !Config.options.flash)
    }

    component TimeField: TextField {
        required property string key

        width: 56
        height: 30
        padding: 0
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: Config.options[key]
        color: Theme.c.fg
        font.family: Theme.fontUi
        font.pixelSize: 14
        inputMask: "99:99"
        background: Rectangle {
            radius: 6
            color: Theme.c.p3
            border.width: parent.activeFocus ? 1 : 0
            border.color: Theme.c.ring
        }
        onEditingFinished: Config.set(key, text)
    }
}
