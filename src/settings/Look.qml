pragma Singleton

import Quickshell
import qs.common

Singleton {
    readonly property var c: Theme.light ? Object.assign({}, Theme.c, {
        bg: "#e3dede",
        p2: "#ece8e8",
        p3: "#d9d4d4",
        p4: "#cfcaca",
        card: "#f6f3f3"
    }) : Theme.c
    readonly property var spatial: [.38, 1.21, .22, 1, 1, 1]
}
