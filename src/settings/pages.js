.pragma library

function sw(k, label, desc, o) {
    return Object.assign({ t: "sw", k: k, label: label, desc: desc || "" }, o || {});
}

function level(k, label, o) {
    return Object.assign({ t: "level", k: k, label: label, desc: "" }, o || {});
}

function pair(k, label, desc, opts) {
    return { t: "pair", k: k, label: label, desc: desc, opts: opts };
}

function field(k, label, desc, ph) {
    return { t: "field", k: k, label: label, desc: desc, ph: ph };
}

function sub(text) {
    return { t: "sub", text: text };
}

function prefix(k, label, icon) {
    return { t: "prefix", k: k, label: label, icon: icon };
}

function fact(label, src) {
    return { t: "fact", label: label, src: src };
}

var engines = [
    ["DuckDuckGo", "https://duckduckgo.com/?q="],
    ["Google", "https://www.google.com/search?q="],
    ["Kagi", "https://kagi.com/search?q="],
    ["Startpage", "https://www.startpage.com/do/search?q="],
    ["Brave Search", "https://search.brave.com/search?q="]
];

var pages = [
    { id: "appearance", name: "Appearance", icon: "palette", secs: [
        { title: "", rows: [
            { t: "wall", label: "Wallpaper" },
            pair("theme", "Colours", "If you use light you’re a masochist.", [["dark", "Dark"], ["light", "Light"]])] }
    ] },
    { id: "panels", name: "Panels", icon: "dock_to_bottom", secs: [
        { title: "Bar", rows: [
            pair("barPos", "Position", "", [["bottom", "Bottom"], ["top", "Top"]]),
            level("wsShown", "Workspaces shown")] },
        { title: "Sidebar", rows: [
            sw("corner", "Open from the bottom-right corner", "Hover bottom-right to open the sidebar."),
            sw("cornerScroll", "Scroll in that corner to change the volume", "", { dep: "corner" })] },
        { title: "Notifications", rows: [
            level("notifTimeout", "Stay on screen for"),
            sub("Volume and brightness pop-up"),
            level("osdTimeout", "Stay on screen for")] }
    ] },
    { id: "power", name: "Power", icon: "bolt", secs: [
        { title: "When idle", rows: [
            sub("After no input for"),
            level("idleLock", "Lock the screen", { icon: "lock" }),
            level("idleOff", "Turn screens off", { icon: "desktop_access_disabled" }),
            level("idleSuspend", "Sleep", { icon: "bedtime" })] },
        { title: "Lock screen", rows: [
            sw("lockBoot", "Lock when you log in", "The lock screen becomes your login screen."),
            sw("keyring", "Unlock the keyring with the same password", "So apps can read their saved passwords.")] },
        { title: "Battery", rows: [
            level("batLow", "Low warning"),
            level("batCrit", "Very low warning"),
            { t: "gap" },
            sw("autoSuspend", "Suspend before it runs out", "Your work stays where you left it."),
            level("suspendAt", "Suspend at", { dep: "autoSuspend" }),
            sub("Charging"),
            level("batFull", "Remind me to unplug at", { desc: "Drag to the end for never" })] }
    ] },
    { id: "tools", name: "Tools", icon: "handyman", secs: [
        { title: "Launcher", rows: [
            sw("typo", "Forgive typos", "Short names like GIMP may stop matching."),
            { t: "pick", k: "webUrl", label: "Search the web with" },
            sub("Prefixes"),
            { t: "note", text: "Start a search with one of these to search something else." },
            prefix("actions", "Actions", "bolt"),
            prefix("clipboard", "Clipboard", "content_paste"),
            prefix("emoji", "Emoji", "mood"),
            prefix("maths", "Maths", "calculate"),
            prefix("commands", "Commands", "terminal"),
            prefix("web", "The web", "public")] },
        { title: "Screenshots", rows: [
            field("shotPath", "Save screenshots to", "Leave empty to only copy them.", "~/Pictures/Screenshots"),
            field("recPath", "Save recordings to", "", "~/Videos"),
            sw("hintWin", "Highlight the window under the cursor", "Click it to take the whole window.")] }
    ] },
    { id: "about", name: "About", icon: "info", about: true, secs: [
        { title: "", label: "This computer", rows: [
            fact("Distro", "distro"), fact("Host", "host"), fact("Window manager", "wm"), fact("Kernel", "kernel"), fact("Up for", "up")] },
        { title: "", label: "Tachyon", rows: [
            { t: "link", label: "Source code", logo: "github", url: "https://github.com/asteriau/tachyon" },
            { t: "link", label: "Buy me a coffee", logo: "kofi", url: "https://ko-fi.com/asteriau" }] }
    ] }
];

var idle = [1, 2, 3, 4, 5, 7, 10, 15, 20, 25, 30, 45, 60, 90, 120, 0];

var scales = {
    idleLock: idle,
    idleOff: idle,
    idleSuspend: idle,
    wsShown: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10],
    notifTimeout: [2, 3, 4, 5, 6, 7, 8, 10, 12, 15, 20, 30],
    osdTimeout: [0.5, 1, 1.5, 2, 3, 4, 5],
    batLow: [10, 15, 20, 25, 30, 35, 40, 50],
    batCrit: [2, 3, 4, 5, 6, 8, 10, 15],
    suspendAt: [1, 2, 3, 4, 5, 7, 10],
    batFull: [80, 85, 90, 95, 100]
};

function isIdle(k) {
    return k === "idleLock" || k === "idleOff" || k === "idleSuspend";
}

function isNever(k, v) {
    return (isIdle(k) && v === 0) || (k === "batFull" && v === 100);
}

function stepOf(k, v) {
    var s = scales[k], exact = s.indexOf(v);
    if (exact >= 0)
        return exact;
    var best = 0;
    for (var i = 0; i < s.length; i++)
        if (!(isIdle(k) && s[i] === 0) && Math.abs(s[i] - v) < Math.abs(s[best] - v))
            best = i;
    return best;
}

function valueText(k, v) {
    if (isNever(k, v))
        return "Never";
    if (isIdle(k)) {
        if (v < 60)
            return v + " min";
        if (v === 60)
            return "1 hour";
        return (v % 60 ? (v / 60).toFixed(1) : String(v / 60)) + " hours";
    }
    if (k === "notifTimeout" || k === "osdTimeout")
        return v + " s";
    if (k === "wsShown")
        return String(v);
    return v + "%";
}

function engineName(url) {
    for (var i = 0; i < engines.length; i++)
        if (engines[i][1] === url)
            return engines[i][0];
    return "Custom";
}

function prefixValue(typed, prev) {
    return typed ? typed.charAt(typed.length - 1) : prev;
}

function depOn(dep, opts) {
    if (!dep)
        return true;
    return !!opts[dep];
}

function words(r) {
    if (r.t === "wall")
        return "wallpaper picture background";
    return (r.label || "") + " " + (r.desc || "");
}

function results(term) {
    var t = String(term || "").trim().toLowerCase(), out = [];
    if (!t)
        return out;
    pages.forEach(function (p) {
        p.secs.forEach(function (sc, si) {
            var title = sc.title || sc.label || p.name;
            var all = title.toLowerCase().indexOf(t) >= 0 || p.name.toLowerCase().indexOf(t) >= 0;
            var rows = [], last = "", n = 0, key = p.id + ":" + si;
            sc.rows.forEach(function (r) {
                if (r.t === "sub") {
                    last = r.text;
                    return;
                }
                if (r.t === "note" || r.t === "gap")
                    return;
                var i = n++;
                if (all || words(r).toLowerCase().indexOf(t) >= 0)
                    rows.push({ key: key + ":" + i, row: r, sub: last });
            });
            if (rows.length)
                out.push({ key: key, title: title, page: p.name, rows: rows });
        });
    });
    return out;
}

function typable(t) {
    return !!t && !/[\x00-\x1f\x7f]/.test(t) && t.trim() !== "";
}

function findKey(model, key, gone) {
    for (var i = 0; i < model.count; i++) {
        var it = model.get(i);
        if (it.key === key && it.gone === gone)
            return i;
    }
    return -1;
}

function syncKeys(model, keys, make) {
    for (var i = 0; i < model.count; i++) {
        var it = model.get(i);
        if (!it.gone && keys.indexOf(it.key) < 0)
            model.setProperty(i, "gone", true);
    }
    keys.forEach(function (k, ki) {
        if (findKey(model, k, false) >= 0)
            return;
        var g = findKey(model, k, true);
        if (g >= 0) {
            model.setProperty(g, "gone", false);
            return;
        }
        var at = model.count, rest = keys.slice(ki + 1);
        for (var r = 0; r < rest.length; r++) {
            var j = Math.max(findKey(model, rest[r], false), findKey(model, rest[r], true));
            if (j >= 0) {
                at = j;
                break;
            }
        }
        model.insert(at, make(k));
    });
}

function uptime(secs) {
    var m = Math.floor(secs / 60), h = Math.floor(m / 60), d = Math.floor(h / 24);
    m = m % 60;
    h = h % 24;
    var parts = [];
    if (d)
        parts.push(d + (d === 1 ? " day" : " days"));
    if (h)
        parts.push(h + (h === 1 ? " hour" : " hours"));
    if (m || !parts.length)
        parts.push(m + (m === 1 ? " minute" : " minutes"));
    return parts.slice(0, 2).join(", ");
}

function distro(osRelease) {
    var name = "", ver = "";
    String(osRelease).split("\n").forEach(function (line) {
        var m = line.match(/^(NAME|VERSION_ID)="?([^"]*)"?$/);
        if (!m)
            return;
        if (m[1] === "NAME")
            name = m[2];
        else
            ver = m[2];
    });
    return (name + " " + ver).trim();
}
