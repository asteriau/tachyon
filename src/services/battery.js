.pragma library

function next(state, level, charging, o) {
    var s = Object.assign({ low: false, crit: false, susp: false, full: false }, state || {});
    if (charging) {
        s.low = s.crit = s.susp = false;
        if (o.batFull < 100 && level >= o.batFull && !s.full) {
            s.full = true;
            return { state: s, action: "full" };
        }
        return { state: s, action: "" };
    }
    s.full = false;
    if (o.autoSuspend && level <= o.suspendAt && !s.susp) {
        s.susp = s.crit = s.low = true;
        return { state: s, action: "suspend" };
    }
    if (level <= o.batCrit && !s.crit) {
        s.crit = s.low = true;
        return { state: s, action: "crit" };
    }
    if (level <= o.batLow && !s.low) {
        s.low = true;
        return { state: s, action: "low" };
    }
    return { state: s, action: "" };
}
