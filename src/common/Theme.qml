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

    // Text shadow: one soft drop, scaled to the glyph size. Ink lighter than the
    // surface casts a stronger shadow than ink darker than it, so dark text
    // never gets smudged.
    function castY(size: real): real {
        return Math.max(1, Math.min(5, Math.round(size / 7.5)));
    }

    function castBlur(size: real): real {
        return Math.max(3, Math.min(16, Math.round(size / 3)));
    }

    readonly property color surface: c.bg

    function castAlpha(ink: color): real {
        const luma = k => .2126 * k.r + .7152 * k.g + .0722 * k.b;
        const t = Math.max(0, Math.min(1, (luma(ink) - luma(surface)) / .6));
        return (.2 + .5 * t * t * (3 - 2 * t)) * ink.a;
    }
}
