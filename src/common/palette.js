.pragma library

var dark = {
    bg: "#151515",
    p2: "#181818",
    p3: "#1e1e1e",
    p4: "#262626",
    card: "#1c1c1c",
    fg: "#e8e3e3",
    fg2: "#9a9595",
    fg3: "#6f6b6b",
    accent: "#8da3b9",
    ink: "#151515",
    red: "#b66467",
    green: "#8c977d",
    dotEmpty: "#2e2e2e",
    dotOcc: "#5c5858",
    hair: Qt.rgba(232 / 255, 227 / 255, 227 / 255, .07),
    ctl: Qt.rgba(232 / 255, 227 / 255, 227 / 255, .06),
    sel: "#2e2e2e",
    ring: Qt.rgba(74 / 255, 70 / 255, 68 / 255, .47)
};

var light = {
    bg: "#e8e3e3",
    p2: "#e0dbdb",
    p3: "#d6d1d1",
    p4: "#cbc6c6",
    card: "#f6f3f3",
    fg: "#151515",
    fg2: "#504c4c",
    fg3: "#6b6767",
    accent: "#8da3b9",
    ink: "#151515",
    red: "#b66467",
    green: "#8c977d",
    dotEmpty: "#d4cfcf",
    dotOcc: "#bab5b5",
    hair: Qt.rgba(21 / 255, 21 / 255, 21 / 255, .08),
    ctl: Qt.rgba(21 / 255, 21 / 255, 21 / 255, .06),
    sel: "#f6f3f3",
    ring: Qt.rgba(21 / 255, 21 / 255, 21 / 255, .1)
};

var curves = {
    ease: [.2, 0, 0, 1, 1, 1],
    effects: [.34, .8, .34, 1, 1, 1],
    acc: [.3, 0, .8, .15, 1, 1],
    spatial: [.38, 1.21, .22, 1, 1, 1],
    dec: [.05, .7, .1, 1, 1, 1],
    exit: [.66, 0, .66, .2, 1, 1]
};

function tokens(mode) {
    return mode === "light" ? light : dark;
}
