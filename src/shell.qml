import QtQuick
import Quickshell
import qs.common
import qs.bar
import qs.calendar
import qs.core
import qs.desktop
import qs.launcher
import qs.lock
import qs.notif
import qs.osd
import qs.player
import qs.polkit
import qs.reload
import qs.services
import qs.session
import qs.sidebar
import "bar/bar.js" as B

ShellRoot {
    Shortcuts {}
    Ipc {}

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

    Variants {
        model: Screens.list.filter(s => B.onScreen(s.name, Config.options.barSome, Config.options.barMons))

        Bar {}
    }

    Component.onCompleted: {
        void Config.options;
        void Theme.c;
        void Calm;
        void Idle;
    }
}
