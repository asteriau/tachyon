pragma Singleton

import Quickshell
import qs.common

Singleton {
    readonly property var c: Object.assign({}, Theme.c, Theme.light ? {
        accent: "#5f7690",
        el1: "#efebeb",
        el2: "#f5f2f2",
        el3: "#fbf9f9"
    } : {
        el1: "#1b1b1b",
        el2: "#232323",
        el3: "#2b2b2b"
    })
}
