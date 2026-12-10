pragma Singleton

import Quickshell

Singleton {
    id: root

    property bool launcher: false
    property bool sidebar: false
    property bool session: false
    property bool cheatsheet: false
    property bool region: false
    property bool calendar: false
    property bool player: false
    property var bars: []
    property var handoff: null
    property string drawn: ""
    property bool lock: false

    property string launcherQuery: ""
    property string launcherTab: "apps"
    property string regionMode: "copy"
    property string cheatQuery: ""
    onCheatsheetChanged: if (!cheatsheet) cheatQuery = ""
    onLauncherChanged: if (!launcher) launcherQuery = ""

    readonly property var popups: ["launcher", "sidebar", "session", "cheatsheet", "region", "calendar", "player"]

    function toggle(name: string): bool {
        if (name === "lock") {
            lock = true;
            return true;
        }
        if (popups.indexOf(name) === -1)
            return false;
        const open = !root[name];
        for (const p of popups)
            root[p] = p === name ? open : false;
        return true;
    }
}
