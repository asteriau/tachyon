import QtQuick
import QtQuick.Effects
import qs.common

// The soft shadow of `source`, drawn where the source sits in their shared parent.
// Hide the source yourself if it's only a stand-in for what casts the shadow.
MultiEffect {
    property real size: 15
    property color ink: Theme.c.fg

    x: source ? source.x : 0
    y: (source ? source.y : 0) + Theme.castY(size)
    width: source ? source.width : 0
    height: source ? source.height : 0
    blurEnabled: true
    blur: 1
    blurMax: Theme.castBlur(size)
    brightness: -1
    opacity: Theme.castAlpha(ink)
}
