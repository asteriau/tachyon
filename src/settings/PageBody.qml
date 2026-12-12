import QtQuick
import qs.widgets
import "pages.js" as P

Flickable {
    id: root

    readonly property bool isResults: false
    property int index: 0
    property real rise: 8
    readonly property var pg: P.pages[index]

    contentWidth: width
    contentHeight: Math.max(height, col.height + 58)
    boundsBehavior: Flickable.StopAtBounds
    opacity: 0
    transform: Translate {
        y: root.rise
    }

    Column {
        id: col
        x: root.pg.about ? (root.width - width) / 2 : 28
        y: root.pg.about ? Math.max(0, (root.height - 58 - 28 - height) / 2 + 18) : 18
        width: Math.min(600, root.width - 68)

        Label {
            visible: !root.pg.about
            x: 14
            height: 52
            size: 20
            weight: 560
            text: root.pg.name
            color: Look.c.fg
        }

        Repeater {
            model: root.pg.about ? [] : root.pg.secs

            Block {
                required property var modelData
                required property int index
                title: modelData.title
                label: modelData.label ?? ""
                rows: modelData.rows
                first: index === 0
            }
        }

        Loader {
            active: !!root.pg.about
            width: parent.width
            sourceComponent: About {}
        }
    }
}
