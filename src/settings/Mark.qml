import QtQuick
import qs.common

Rectangle {
    id: root

    property string term: ""
    property bool on: true
    readonly property Text t: parent
    readonly property string q: term.trim().toLowerCase()
    readonly property int at: q && t ? t.text.toLowerCase().indexOf(q) : -1

    visible: on && at >= 0
    z: -1
    x: t.leftPadding + before.advanceWidth - 1
    y: t.topPadding + Math.max(0, (t.height - t.topPadding - t.bottomPadding - t.contentHeight) / 2) + (t.contentHeight / Math.max(1, t.lineCount) - height) / 2
    width: hit.advanceWidth + 2
    height: metrics.height
    radius: 3
    color: Theme.alpha(Look.c.accent, 0.28)

    TextMetrics {
        id: before
        font: root.t.font
        text: root.at >= 0 ? root.t.text.slice(0, root.at) : ""
    }

    TextMetrics {
        id: hit
        font: root.t.font
        text: root.at >= 0 ? root.t.text.substr(root.at, root.q.length) : ""
    }

    FontMetrics {
        id: metrics
        font: root.t.font
    }
}
