.pragma library

function group(list) {
    var byApp = {}, order = [];
    list.slice().sort(function (a, b) { return b.time - a.time; }).forEach(function (n) {
        if (!byApp[n.app]) {
            byApp[n.app] = { app: n.app, items: [] };
            order.push(byApp[n.app]);
        }
        byApp[n.app].items.push(n);
    });
    return order;
}

function ago(then, now) {
    var m = Math.floor((now - then) / 60000);
    if (m < 1)
        return "now";
    if (m < 60)
        return m + "m";
    var h = Math.floor(m / 60);
    if (h < 24)
        return h + "h";
    return Math.floor(h / 24) + "d";
}

function uptime(s) {
    var d = Math.floor(s / 86400), h = Math.floor(s % 86400 / 3600), m = Math.floor(s % 3600 / 60);
    if (d)
        return "Up " + d + "d, " + h + "h";
    if (h)
        return "Up " + h + "h, " + m + "m";
    return "Up " + m + "m";
}

function count(n) {
    if (!n)
        return "No notifications";
    return n + (n === 1 ? " notification" : " notifications");
}
