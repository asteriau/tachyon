.pragma library

var schema = {
    theme: { def: "dark", kind: "enum", values: ["dark", "light"] },
    wallpaper: { def: "", kind: "string" },
    barPos: { def: "bottom", kind: "enum", values: ["top", "bottom"] },
    barHide: { def: false, kind: "bool" },

    earbang: { def: true, kind: "bool" },
    maxInc: { def: 10, kind: "int", min: 1, max: 50, step: 1 },
    volLimit: { def: 100, kind: "int", min: 10, max: 150, step: 5 },
    batLow: { def: 20, kind: "int", min: 5, max: 50, step: 1 },
    batCrit: { def: 5, kind: "int", min: 1, max: 30, step: 1 },
    autoSuspend: { def: true, kind: "bool" },
    suspendAt: { def: 3, kind: "int", min: 1, max: 20, step: 1 },
    batFull: { def: 100, kind: "int", min: 80, max: 100, step: 1 },
    idleLock: { def: 5, kind: "int", min: 0, max: 120, step: 1 },
    idleOff: { def: 10, kind: "int", min: 0, max: 120, step: 1 },
    idleSuspend: { def: 30, kind: "int", min: 0, max: 120, step: 1 },

    wsShown: { def: 5, kind: "int", min: 1, max: 10, step: 1 },
    barSome: { def: false, kind: "bool" },
    barMons: { def: "", kind: "string" },

    lockBoot: { def: true, kind: "bool" },
    keyring: { def: true, kind: "bool" },
    corner: { def: true, kind: "bool" },
    cornerScroll: { def: true, kind: "bool" },
    notifTimeout: { def: 7, kind: "int", min: 1, max: 30, step: 1 },
    notifMon: { def: false, kind: "bool" },
    notifMonName: { def: "", kind: "string" },
    osdTimeout: { def: 1, kind: "real", min: 0.5, max: 5, step: 0.5 },
    hintWin: { def: true, kind: "bool" },

    shotPath: { def: "~/Pictures/Screenshots", kind: "string" },
    recPath: { def: "~/Videos", kind: "string" },
    typo: { def: false, kind: "bool" },
    webUrl: { def: "https://duckduckgo.com/?q=", kind: "string" },
    prefixes: {
        def: { actions: ">", clipboard: ";", emoji: ":", maths: "=", commands: "$", web: "?" },
        kind: "object"
    },

    nightAuto: { def: true, kind: "bool" },
    nightFrom: { def: "19:00", kind: "time" },
    nightTo: { def: "06:30", kind: "time" },
    nightWarmth: { def: 55, kind: "int", min: 0, max: 100, step: 1 },
    flash: { def: false, kind: "bool" },
    taskManager: { def: "", kind: "string" }
};

var timeRe = /^([01]\d|2[0-3]):[0-5]\d$/;

function isPlain(v) {
    return v !== null && typeof v === "object" && !Array.isArray(v);
}

function number(s, v) {
    if (typeof v !== "number" || !isFinite(v))
        return s.def;
    var n = Math.min(s.max, Math.max(s.min, v));
    n = s.min + Math.round((n - s.min) / s.step) * s.step;
    n = Math.min(s.max, n);
    return s.kind === "int" ? Math.round(n) : Math.round(n * 1000) / 1000;
}

function prefixes(def, v) {
    var out = {};
    for (var k in def) {
        var p = isPlain(v) ? v[k] : undefined;
        out[k] = typeof p === "string" && p.length === 1 ? p : def[k];
    }
    return out;
}

function one(s, v) {
    switch (s.kind) {
    case "bool":
        return typeof v === "boolean" ? v : s.def;
    case "int":
    case "real":
        return number(s, v);
    case "string":
        return typeof v === "string" ? v : s.def;
    case "enum":
        return s.values.indexOf(v) !== -1 ? v : s.def;
    case "time":
        return typeof v === "string" && timeRe.test(v) ? v : s.def;
    case "object":
        return prefixes(s.def, v);
    }
    return s.def;
}

function validate(raw) {
    var src = isPlain(raw) ? raw : {};
    var out = {};
    for (var k in schema)
        out[k] = one(schema[k], src[k]);
    return out;
}
