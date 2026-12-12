import QtQuick
import qs.common
import qs.widgets

Item {
    id: root

    required property var row
    property string term: ""

    width: parent?.width ?? 0
    height: Math.max(44, words.implicitHeight + 11)

    Column {
        id: words
        x: 12
        width: parent.width - x - box.width - 20
        anchors.verticalCenter: parent.verticalCenter
        spacing: 1

        Label {
            width: parent.width
            size: 14
            wrapMode: Text.Wrap
            text: root.row.label

            Mark {
                term: root.term
            }
            color: Look.c.fg
        }

        Label {
            width: parent.width
            visible: text !== ""
            size: 12
            wrapMode: Text.Wrap
            text: root.row.desc ?? ""

            Mark {
                term: root.term
                on: root.row.label.toLowerCase().indexOf(root.term.trim().toLowerCase()) < 0
            }
            color: Look.c.fg3
        }
    }

    Field {
        id: box
        anchors.right: parent.right
        anchors.rightMargin: 44
        anchors.verticalCenter: parent.verticalCenter
        value: Config.options[root.row.k]
        placeholder: root.row.ph ?? ""
        onEdited: v => Config.set(root.row.k, v)
    }
}
