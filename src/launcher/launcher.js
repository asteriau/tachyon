.pragma library

function fuzzy(q, text) {
    q = q.toLowerCase();
    var t = text.toLowerCase(), ti = 0, score = 0, run = 0, hit = [];
    for (var i = 0; i < q.length; i++) {
        var ch = q[i];
        if (ch === " ")
            continue;
        var at = t.indexOf(ch, ti);
        if (at < 0)
            return null;
        var start = at === 0 || /[\s\-._]/.test(t[at - 1]);
        run = at === ti && hit.length ? run + 1 : 0;
        score += 1 + run * 3 + (start ? 4 : 0) + (at === 0 ? 6 : 0) - Math.min(at - ti, 6) * .3;
        hit.push(at);
        ti = at + 1;
    }
    return { score: score - t.length * .02, hit: hit };
}

function forgiving(q, text) {
    var exact = fuzzy(q, text);
    if (exact || q.length < 4)
        return exact;
    var best = null;
    for (var i = 0; i < q.length; i++) {
        var f = fuzzy(q.slice(0, i) + q.slice(i + 1), text);
        if (f && (!best || f.score > best.score))
            best = f;
    }
    if (best)
        best.score -= 3;
    return best;
}

function route(raw, tab, pre) {
    if (tab === "clip")
        return { mode: "clip", rest: raw.trim() };
    var names = ["actions", "clipboard", "emoji", "maths", "commands", "web"];
    var modes = { actions: "actions", clipboard: "clip", emoji: "emoji", maths: "maths", commands: "run", web: "web" };
    for (var i = 0; i < names.length; i++) {
        var p = pre[names[i]];
        if (p && raw.indexOf(p) === 0)
            return { mode: modes[names[i]], rest: raw.slice(p.length).trim() };
    }
    return { mode: "apps", rest: raw.trim() };
}

function mathsish(q) {
    return /^[\d(.]/.test(q) && (/^[\d\s.+\-*/%^()×÷]+$/.test(q) || /^[\d(.].*(sqrt|sin|cos|tan|log|ln|abs|pi|round|floor|ceil)/.test(q)) && /[+\-*/%^()×÷]|sqrt|pi/.test(q);
}

function clipLine(line) {
    var tab = line.indexOf("\t");
    if (tab < 1)
        return null;
    var id = line.slice(0, tab), text = line.slice(tab + 1);
    var m = /^\[\[ binary data (.+?) (\w+) (\d+)x(\d+) \]\]$/.exec(text);
    if (m)
        return { id: id, text: "Image", image: { size: m[1], kind: m[2], w: +m[3], h: +m[4] } };
    return { id: id, text: text, image: null };
}

function colour(t) {
    var s = t.trim().toLowerCase();
    if (/^#[0-9a-f]{6}$/.test(s))
        return s;
    if (/^#[0-9a-f]{3}$/.test(s))
        return "#" + s[1] + s[1] + s[2] + s[2] + s[3] + s[3];
    return "";
}

function rgb(h) {
    var n = parseInt(h.slice(1), 16);
    return "rgb(" + (n >> 16) + ", " + ((n >> 8) & 255) + ", " + (n & 255) + ")";
}

function isLink(t) {
    return /^https?:\/\/\S+$/.test(t.trim());
}

function unfinished(q) {
    var t = q.trim();
    if (!t || /[+\-*/%^×÷(.,]$/.test(t))
        return true;
    var open = (t.match(/\(/g) || []).length, shut = (t.match(/\)/g) || []).length;
    return open > shut;
}
