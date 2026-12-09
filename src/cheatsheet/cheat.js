.pragma library

var MODS = [[4, "Ctrl"], [64, "Super"], [1, "Shift"], [8, "Alt"]];

var NAMES = {
    slash: "/", period: ".", comma: ",", minus: "−", equal: "=", semicolon: ";", apostrophe: "'", grave: "`",
    bracketleft: "[", bracketright: "]", backslash: "\\", return: "Enter", space: "Space", escape: "Escape",
    tab: "Tab", delete: "Delete", backspace: "Backspace", print: "Print", page_up: "PgUp", prior: "PgUp",
    page_down: "PgDn", next: "PgDn", home: "Home", end: "End", insert: "Insert",
    left: "←", right: "→", up: "↑", down: "↓",
    "mouse:272": "LMB", "mouse:273": "RMB", "mouse:274": "MMB",
    mouse_down: "Scroll down", mouse_up: "Scroll up",
    super_l: "Super", super_r: "Super", control_l: "Ctrl", control_r: "Ctrl", alt_l: "Alt", alt_r: "Alt", shift_l: "Shift", shift_r: "Shift"
};

var ICONS = {
    shell: "", utilities: "", window: "", windows: "", workspace: "", workspaces: "",
    screen: "", media: "", session: "", app: "", apps: ""
};

var ARROWS = ["←", "↑", "→", "↓"];
var DIRS = { left: "←", right: "→", up: "↑", down: "↓" };

function icon(cat) {
    return ICONS[String(cat).toLowerCase()] || "";
}

function keyName(k) {
    var s = String(k);
    var n = NAMES[s.toLowerCase()];
    if (n)
        return n;
    if (/^XF86/.test(s))
        return s.slice(4).replace(/([a-z])([A-Z])/g, "$1 $2");
    if (s.length === 1)
        return s.toUpperCase();
    return s.charAt(0).toUpperCase() + s.slice(1);
}

function combo(mask, key) {
    var out = [];
    for (var i = 0; i < MODS.length; i++)
        if (mask & MODS[i][0])
            out.push(MODS[i][1]);
    var k = keyName(key);
    if (out.indexOf(k) === -1)
        out.push(k);
    return out;
}

function label(d) {
    return d.replace(/\s*>>.*$/, "").replace(/\[(\d+)-(\d+)\]/, "$1–$2").trim();
}

function rangeKey(lbl, k) {
    return /\d+–\d+/.test(lbl) && /^[0-9]$/.test(k) ? "1–0" : k;
}

function group(binds) {
    var cats = [], byCat = {};
    for (var i = 0; i < binds.length; i++) {
        var b = binds[i], d = b.description || "";
        var at = d.indexOf(": ");
        if (at < 1)
            continue;
        var cat = d.slice(0, at).trim(), lbl = label(d.slice(at + 2));
        if (!lbl)
            continue;
        if (!byCat[cat]) {
            byCat[cat] = { cat: cat, icon: icon(cat), rows: [] };
            cats.push(byCat[cat]);
        }
        var keys = combo(b.modmask || 0, b.key);
        keys[keys.length - 1] = rangeKey(lbl, keys[keys.length - 1]);
        var c = byCat[cat], dup = false;
        for (var j = 0; j < c.rows.length; j++)
            if (c.rows[j].d === lbl && c.rows[j].keys.join("+") === keys.join("+"))
                dup = true;
        if (!dup)
            c.rows.push({ d: lbl, keys: keys, mask: b.modmask || 0 });
    }
    for (var n = 0; n < cats.length; n++)
        cats[n].rows = mergeDirections(cats[n].rows);
    return cats;
}

function mergeDirections(rows) {
    var out = [], seen = {};
    for (var i = 0; i < rows.length; i++) {
        var r = rows[i], m = r.d.match(/^(.*\S)\s+(left|right|up|down)$/i);
        var last = r.keys[r.keys.length - 1];
        if (!m || ARROWS.indexOf(last) === -1) {
            out.push(r);
            continue;
        }
        var id = m[1].toLowerCase() + "|" + r.mask;
        if (seen[id]) {
            seen[id].dirs.push(DIRS[m[2].toLowerCase()]);
            continue;
        }
        var row = { d: m[1], keys: r.keys.slice(0, -1), mask: r.mask, dirs: [DIRS[m[2].toLowerCase()]] };
        seen[id] = row;
        out.push(row);
    }
    for (var j = 0; j < out.length; j++) {
        var o = out[j];
        if (!o.dirs)
            continue;
        if (o.dirs.length === 1) {
            o.keys.push(o.dirs[0]);
            o.d = o.d + " " + ({ "←": "left", "→": "right", "↑": "up", "↓": "down" })[o.dirs[0]];
        } else {
            var sorted = ARROWS.filter(function (a) { return o.dirs.indexOf(a) !== -1; });
            o.keys.push(sorted.join(""));
            o.d = o.d + (sorted.length === 4 ? " in a direction" : sorted.length === 2 && sorted[0] === "←" && sorted[1] === "→" ? " left or right" : " " + sorted.join(""));
        }
        delete o.dirs;
    }
    return out;
}

function matches(q, cat, row) {
    var t = q.trim().toLowerCase();
    if (!t)
        return true;
    var keys = row.keys.map(function (k) { return k.toLowerCase(); });
    return row.d.toLowerCase().indexOf(t) !== -1 || cat.toLowerCase().indexOf(t) !== -1
        || keys.some(function (k) { return k.indexOf(t) === 0; }) || keys.join(" ").indexOf(t) !== -1;
}

function pack(hs, w, gap, maxCols) {
    var order = hs.map(function (h, i) { return { h: h, i: i }; }).filter(function (o) { return o.h > 0; });
    order.sort(function (a, b) { return b.h - a.h || a.i - b.i; });
    var n = Math.max(1, Math.min(maxCols, order.length)), cols = [];
    for (var c = 0; c < n; c++)
        cols.push(0);
    var pos = hs.map(function () { return null; });
    order.forEach(function (o) {
        var col = 0;
        for (var k = 1; k < n; k++)
            if (cols[k] < cols[col])
                col = k;
        pos[o.i] = { x: col * (w + gap), y: cols[col] };
        cols[col] += o.h + gap;
    });
    var used = cols.filter(function (h) { return h > 0; }).length;
    return {
        pos: pos,
        w: used ? used * (w + gap) - gap : 0,
        h: Math.max(0, Math.max.apply(null, cols) - gap)
    };
}
