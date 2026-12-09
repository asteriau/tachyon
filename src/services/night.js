.pragma library

function minutes(t) {
    var p = t.split(":");
    return +p[0] * 60 + +p[1];
}

function inside(d, from, to) {
    var now = d.getHours() * 60 + d.getMinutes(), a = minutes(from), b = minutes(to);
    if (a === b)
        return false;
    return a < b ? now >= a && now < b : now >= a || now < b;
}

function pad(n) {
    return (n < 10 ? "0" : "") + n;
}

function hm(min) {
    min = ((Math.round(min) % 1440) + 1440) % 1440;
    return pad(Math.floor(min / 60)) + ":" + pad(min % 60);
}

function sun(d, lat) {
    var start = new Date(d.getFullYear(), 0, 1);
    var day = Math.floor((d - start) / 86400000) + 1;
    var decl = 23.44 * Math.sin(2 * Math.PI * (284 + day) / 365) * Math.PI / 180;
    var phi = lat * Math.PI / 180;
    var cos = -Math.tan(phi) * Math.tan(decl);
    var half = Math.acos(Math.max(-1, Math.min(1, cos))) * 180 / Math.PI * 4;
    var noon = 720 + start.getTimezoneOffset() - d.getTimezoneOffset();
    return { rise: hm(noon - half), set: hm(noon + half) };
}
