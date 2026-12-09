import QtQuick
import Quickshell
import qs.common
import qs.bar
import qs.calendar
import qs.cheatsheet
import qs.core
import qs.desktop
import qs.launcher
import qs.lock
import qs.notif
import qs.osd
import qs.player
import qs.polkit
import qs.region
import qs.reload
import qs.services
import qs.session
import qs.sidebar
import "bar/bar.js" as B

ShellRoot {
    Shortcuts {
        id: shortcuts
    }

    Ipc {
        shortcuts: shortcuts
    }

    Variants {
        model: Config.options.wallpaper ? Screens.list : []

        Wallpaper {}
    }

    Osd {}

    Popups {}

    Sidebar {}

    Calendar {}

    Player {}

    Launcher {}

    SessionMenu {}

    Polkit {}

    Reload {}

    Lock {}

    Region {}

    Cheatsheet {}

    Variants {
        model: Screens.list.filter(s => B.onScreen(s.name, Config.options.barSome, Config.options.barMons))

        Bar {}
    }

    Variants {
        model: Config.options.corner ? Screens.list : []

        Corner {}
    }

    Component.onCompleted: {
        void Config.options;
        void Theme.c;
        void Calm;
        void Idle;
        void Battery;
    }
}
