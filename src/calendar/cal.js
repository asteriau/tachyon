.pragma library

var months = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"];

function grid(year, month, today) {
    var first = new Date(year, month, 1);
    var lead = (first.getDay() + 6) % 7;
    var out = [];
    for (var i = 0; i < 42; i++) {
        var d = new Date(year, month, 1 - lead + i);
        out.push({
            day: d.getDate(),
            out: d.getMonth() !== month,
            today: d.getFullYear() === today.getFullYear() && d.getMonth() === today.getMonth() && d.getDate() === today.getDate()
        });
    }
    return out;
}

function title(year, month) {
    return months[month] + " " + year;
}

function shift(year, month, by) {
    var d = new Date(year, month + by, 1);
    return { year: d.getFullYear(), month: d.getMonth() };
}
