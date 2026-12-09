import QtQuick
import qs.common
import qs.widgets

Label {
    property bool first: false

    leftPadding: 14
    topPadding: first ? 2 : 14
    bottomPadding: 4
    height: implicitHeight
    size: 12
    style: Text.Normal
    color: Theme.c.fg3
    verticalAlignment: Text.AlignTop
}
