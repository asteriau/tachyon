pragma Singleton

import QtQuick
import Quickshell
import "palette.js" as P

Singleton {
    readonly property bool light: Config.options.theme === "light"
    readonly property var c: P.tokens(light ? "light" : "dark")
    readonly property var curves: P.curves

    readonly property string fontUi: "Google Sans Flex"
    readonly property string fontIcon: "Material Symbols Rounded"
    readonly property string fontMono: "JetBrainsMono Nerd Font"

    function alpha(c: color, a: real): color {
        return Qt.rgba(c.r, c.g, c.b, a);
    }
}
