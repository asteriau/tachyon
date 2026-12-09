import QtQuick
import Quickshell
import qs.common
import qs.bar
import qs.calendar
import qs.core
import qs.notif
import qs.osd
import qs.player
import qs.services
import qs.sidebar
import "bar/bar.js" as B

ShellRoot {
    Shortcuts {}
    Ipc {}

    Osd {}

    Popups {}

    Sidebar {}

    Calendar {}

    Player {}

    Variants {
        model: Screens.list.filter(s => B.onScreen(s.name, Config.options.barSome, Config.options.barMons))

        Bar {}
    }

    Component.onCompleted: {
        void Config.options;
        void Theme.c;
        void Calm;
    }
}
