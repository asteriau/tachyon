import QtQuick
import qs.widgets

Item {
    id: root

    required property var row
    property bool first: false
    property string term: ""

    width: parent?.width ?? 0
    height: kind.item ? kind.item.height : 0

    Loader {
        id: kind
        width: parent.width
        sourceComponent: ({
                sw: switchRow,
                pair: pairRow,
                level: levelRow,
                field: fieldRow,
                pick: pickRow,
                prefix: prefixRow,
                wall: wallRow,
                link: linkRow,
                fact: factRow,
                sub: subRow,
                note: noteRow,
                gap: gapRow
            })[root.row.t] ?? null
    }

    Component {
        id: switchRow
        SwitchRow {
            row: root.row
            term: root.term
        }
    }

    Component {
        id: pairRow
        PairRow {
            row: root.row
            term: root.term
        }
    }

    Component {
        id: levelRow
        LevelRow {
            row: root.row
            term: root.term
        }
    }

    Component {
        id: fieldRow
        FieldRow {
            row: root.row
            term: root.term
        }
    }

    Component {
        id: pickRow
        PickRow {
            row: root.row
            term: root.term
        }
    }

    Component {
        id: prefixRow
        PrefixRow {
            row: root.row
            term: root.term
        }
    }

    Component {
        id: wallRow
        WallRow {
            term: root.term
        }
    }

    Component {
        id: linkRow
        LinkRow {
            row: root.row
            term: root.term
        }
    }

    Component {
        id: factRow
        Item {
            width: parent?.width ?? 0
            height: 44

            Label {
                x: 12
                anchors.verticalCenter: parent.verticalCenter
                size: 14
                text: root.row.label
                color: Look.c.fg2

                Mark {
                    term: root.term
                }
            }

            Label {
                anchors.right: parent.right
                anchors.rightMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                size: 14
                text: Sys.value(root.row.src)
                color: Look.c.fg
            }
        }
    }

    Component {
        id: subRow
        Label {
            width: parent?.width ?? 0
            leftPadding: 12
            rightPadding: 12
            topPadding: root.first ? 8 : 12
            bottomPadding: 2
            size: 12
            color: Look.c.fg3
            text: root.row.text
        }
    }

    Component {
        id: noteRow
        Label {
            width: parent?.width ?? 0
            leftPadding: 12
            rightPadding: 12
            topPadding: 1
            bottomPadding: 10
            size: 12
            wrapMode: Text.Wrap
            color: Look.c.fg3
            text: root.row.text
        }
    }

    Component {
        id: gapRow
        Item {
            width: parent?.width ?? 0
            height: 8
        }
    }
}
