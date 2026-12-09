.pragma library

function dotState(id, activeId, occupied) {
    if (id === activeId)
        return "act";
    return occupied.indexOf(id) !== -1 ? "occ" : "empty";
}

function onScreen(name, some, mons) {
    if (!some)
        return true;
    var list = mons.split(/[\s,]+/).filter(function (m) { return m.length; });
    if (!list.length)
        return true;
    var n = name.toLowerCase();
    return list.some(function (m) { return m.toLowerCase() === n; });
}

function volumeAfter(current, delta, earbang, limit) {
    var top = earbang ? limit / 100 : 1;
    var next = Math.max(0, Math.min(top, current + delta));
    if (current > top && delta > 0)
        next = current;
    return Math.round(next * 100) / 100;
}

var days = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
var months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];

function pad(n) {
    return n < 10 ? "0" + n : "" + n;
}

function clock(d) {
    return days[d.getDay()] + " " + d.getDate() + " " + months[d.getMonth()] + ", " + pad(d.getHours()) + ":" + pad(d.getMinutes());
}
