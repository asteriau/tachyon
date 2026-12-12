import QtQuick
import qs.widgets

Column {
    id: root

    property string title
    property string label
    property var rows: []
    property bool first: false

    width: parent?.width ?? 0

    Label {
        visible: root.title !== ""
        x: 14
        topPadding: root.first ? 6 : 44
        bottomPadding: 4
        size: 15
        weight: 560
        text: root.title
        color: Look.c.fg
    }

    Label {
        visible: root.label !== ""
        x: 14
        topPadding: 26
        bottomPadding: 6
        size: 12
        text: root.label
        color: Look.c.fg3
    }

    Rectangle {
        x: 6
        width: parent.width - 6
        height: body.height + 8
        radius: 12
        color: Look.c.el1

        Column {
            id: body
            x: 4
            y: 4
            width: parent.width - 8

            Repeater {
                model: root.rows

                SetRow {
                    required property var modelData
                    required property int index
                    row: modelData
                    first: index === 0
                }
            }
        }
    }
}
