import QtQuick
import qs.services

Column {
    id: root

    readonly property var options: [
        { min: 15, glyph: "timer", name: "For 15 minutes" },
        { min: 30, glyph: "timer", name: "For 30 minutes" },
        { min: 60, glyph: "timer", name: "For 1 hour" },
        { min: 0, glyph: "all_inclusive", name: "Until I turn it off" }
    ]

    width: parent?.width ?? 380

    Repeater {
        model: root.options

        Choice {
            required property var modelData
            readonly property bool chosen: KeepAwake.on && KeepAwake.minutes === modelData.min
            glyph: modelData.glyph
            name: modelData.name
            checked: chosen
            note: chosen ? (KeepAwake.until ? "Until " + Qt.formatTime(new Date(KeepAwake.until), "hh:mm") : "On") : ""
            onPicked: KeepAwake.set(!chosen, modelData.min)
        }
    }
}
