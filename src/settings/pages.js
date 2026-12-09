.pragma library

function sw(k, label, desc, o) {
    return Object.assign({ t: "sw", k: k, label: label, desc: desc }, o || {});
}

function st(k, label, desc, min, max, step, unit, o) {
    return Object.assign({ t: "step", k: k, label: label, desc: desc, min: min, max: max, step: step, unit: unit }, o || {});
}

function sg(k, label, desc, opts, o) {
    return Object.assign({ t: "seg", k: k, label: label, desc: desc, opts: opts }, o || {});
}

function fd(k, label, desc, ph, o) {
    return Object.assign({ t: "field", k: k, label: label, desc: desc, ph: ph }, o || {});
}

var pages = [
    { name: "Quick", icon: "instant_mix", sub: "The few things you’ll actually change.", secs: [
        { title: "Wallpaper and colours", icon: "format_paint", rows: [{ t: "wall", label: "Current wallpaper", desc: "" },
            sg("theme", "Appearance", "Light mode is for masochists.", [["dark", "Dark", "dark_mode"], ["light", "Light", "light_mode"]])] },
        { title: "Bar", icon: "screenshot_monitor", rows: [
            sg("barPos", "Position", "", [["top", "Top"], ["bottom", "Bottom"]]),
            sw("barHide", "Hide automatically", "It poofs then appears again when you hover over it.")] }
    ] },
    { name: "General", icon: "browse", sub: "The things you’ll set once and forget.", secs: [
        { title: "Audio", icon: "volume_up", rows: [
            sw("earbang", "Protect your ears", "Stops sudden jumps in volume and caps how loud it goes."),
            st("maxInc", "Largest single step", "", 1, 50, 1, "%", { dep: "earbang", indent: true }),
            st("volLimit", "Volume limit", "", 10, 150, 5, "%", { dep: "earbang", indent: true })] },
        { title: "Battery", icon: "battery_android_full", rows: [
            st("batLow", "Low warning", "A notification when the battery drops to this.", 5, 50, 1, "%"),
            st("batCrit", "Critical warning", "", 1, 30, 1, "%"),
            sw("autoSuspend", "Suspend when nearly empty", "Saves your session before the battery dies."),
            st("suspendAt", "Suspend at", "", 1, 20, 1, "%", { dep: "autoSuspend", indent: true }),
            st("batFull", "Full warning", "Tells you to unplug. At 100% it says nothing.", 80, 100, 1, "%")] },
        { title: "When idle", icon: "bedtime", rows: [
            st("idleLock", "Lock after", "Keep awake in the sidebar pauses all three.", 0, 60, 1, "min"),
            st("idleOff", "Screen off after", "", 0, 60, 1, "min"),
            st("idleSuspend", "Suspend after", "", 0, 120, 5, "min")] }
    ] },
    { name: "Bar", icon: "toast", sub: "It’s a bar. There isn’t much to it.", secs: [
        { title: "Workspaces", icon: "workspaces", rows: [
            st("wsShown", "Workspaces shown", "", 1, 10, 1, "")] },
        { title: "Monitors", icon: "monitor", rows: [
            sw("barSome", "Only on some monitors", ""),
            fd("barMons", "Monitors", "Separate them with commas.", "e.g. DP-1, HDMI-A-1", { dep: "barSome", indent: true, w: 220 })] }
    ] },
    { name: "Interface", icon: "bottom_app_bar", sub: "The bits that pop up over everything else.", secs: [
        { title: "Lock screen", icon: "lock", rows: [
            sw("lockBoot", "Lock when you log in", "Shows the lock screen at startup, so it doubles as your login screen."),
            sw("keyring", "Also unlock the keyring", "Your browser and other apps get their saved passwords without asking again.")] },
        { title: "Sidebar", icon: "right_panel_open", rows: [
            sw("corner", "Open from the corner", "Push the pointer into the screen’s corner by the clock."),
            sw("cornerScroll", "Scroll there for volume", "", { dep: "corner", indent: true })] },
        { title: "Notifications", icon: "notifications", rows: [
            st("notifTimeout", "Stay on screen for", "When the app doesn’t say how long.", 1, 30, 1, "s"),
            sw("notifMon", "Only on one monitor", ""),
            fd("notifMonName", "Monitor", "", "e.g. DP-1", { dep: "notifMon", indent: true, w: 160 })] },
        { title: "On-screen display", icon: "voting_chip", rows: [
            st("osdTimeout", "Stay on screen for", "The volume and brightness pill.", 0.5, 5, 0.5, "s")] },
        { title: "Region selector", icon: "screenshot_frame_2", rows: [
            sw("hintWin", "Highlight windows", "Hover a window, the bar or a popup to take all of it with one click.")] }
    ] },
    { name: "Services", icon: "settings", sub: "Where things get saved, and how they get found.", secs: [
        { title: "Save paths", icon: "file_open", rows: [
            fd("shotPath", "Screenshots", "Leave it empty to only copy them.", "~/Pictures/Screenshots"),
            fd("recPath", "Recordings", "", "~/Videos")] },
        { title: "Search", icon: "search", rows: [
            sw("typo", "Forgive typos", "Finds apps even when you misspell them, though acronyms like GIMP may stop working."),
            { t: "prefixes", label: "Prefixes", desc: "Start a search with one of these to search something else." },
            fd("webUrl", "Web search", "Your query goes on the end.", "https://")] }
    ] },
    { name: "About", icon: "info", about: true }
];

var prefixes = [["Actions", "actions"], ["Clipboard", "clipboard"], ["Emoji", "emoji"], ["Maths", "maths"], ["Commands", "commands"], ["Web", "web"]];

function depOn(dep, opts) {
    if (!dep)
        return true;
    if (dep.charAt(0) === "!")
        return !opts[dep.slice(1)];
    return !!opts[dep];
}

function stepValue(v, d, min, max, step) {
    return Math.min(max, Math.max(min, Math.round((v + step * d) * 10) / 10));
}

function shown(v, step, unit) {
    if (unit === "min" && v === 0)
        return "Never";
    return step < 1 ? Number(v).toFixed(1) : String(v);
}

function at(text, term) {
    if (!text || !term)
        return -1;
    var l = String(text).toLowerCase(), i = l.indexOf(term);
    while (i > 0 && /[A-Za-z0-9À-￿]/.test(l.charAt(i - 1)))
        i = l.indexOf(term, i + 1);
    return i;
}

function hit(text, term) {
    return at(text, term) >= 0;
}

function results(term) {
    var t = String(term || "").trim().toLowerCase(), out = [];
    if (!t)
        return out;
    pages.forEach(function (p) {
        (p.secs || []).forEach(function (sc) {
            var all = hit(sc.title, t) || hit(p.name, t);
            var rows = sc.rows.filter(function (r) {
                return all || hit(r.label, t) || hit(r.desc, t) || (r.t === "wall" && hit("wallpaper", t));
            });
            if (rows.length)
                out.push({ page: p.name, title: sc.title, icon: sc.icon, rows: rows });
        });
    });
    return out;
}

function count(groups) {
    return groups.reduce(function (a, g) { return a + g.rows.length; }, 0);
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
