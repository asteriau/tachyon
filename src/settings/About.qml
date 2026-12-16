import QtQuick
import qs.common
import qs.widgets
import "pages.js" as P

Column {
    width: parent?.width ?? 0

    Column {
        width: parent.width
        topPadding: 20
        bottomPadding: 22

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            textFormat: Text.StyledText
            text: "(\\ /)<br>( <b>. .</b>)<br>c(<font color=\"" + Look.c.red + "\">\"</font>)(<font color=\"" + Look.c.red + "\">\"</font>)"
            color: Look.c.fg
            font.family: Theme.fontMono
            font.pixelSize: 22
            lineHeightMode: Text.FixedHeight
            lineHeight: 26
            renderType: Text.NativeRendering

            TextCast {}
        }

        Item {
            width: 1
            height: 5
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "tachyon"
            color: Look.c.fg
            font.family: Theme.fontMono
            font.pixelSize: 22
            font.weight: 700
            lineHeightMode: Text.FixedHeight
            lineHeight: 26
            renderType: Text.NativeRendering

            TextCast {}
        }

        Item {
            width: 1
            height: 1
        }

        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            size: 14
            text: "A shell that’s not crappy. Probably."
            color: Look.c.fg3
        }
    }

    Repeater {
        model: P.pages.find(p => p.about).secs

        Block {
            required property var modelData
            label: modelData.label
            rows: modelData.rows
        }
    }
}
