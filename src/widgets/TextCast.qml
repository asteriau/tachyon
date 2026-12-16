import QtQuick

// Put inside any Text to give it a shadow. A hidden twin of the text casts it,
// so the real text keeps rendering natively.
Item {
    id: root

    readonly property Text of: parent

    anchors.fill: parent
    z: -1

    Text {
        id: twin
        anchors.fill: parent
        visible: false
        color: "black"
        text: root.of.text
        textFormat: root.of.textFormat
        font: root.of.font
        renderType: root.of.renderType
        horizontalAlignment: root.of.horizontalAlignment
        verticalAlignment: root.of.verticalAlignment
        wrapMode: root.of.wrapMode
        elide: root.of.elide
        maximumLineCount: root.of.maximumLineCount
        lineHeight: root.of.lineHeight
        lineHeightMode: root.of.lineHeightMode
        topPadding: root.of.topPadding
        bottomPadding: root.of.bottomPadding
        leftPadding: root.of.leftPadding
        rightPadding: root.of.rightPadding
    }

    Cast {
        source: twin
        size: root.of.font.pixelSize > 0 ? root.of.font.pixelSize : root.of.font.pointSize * 4 / 3
        ink: root.of.color
    }
}
