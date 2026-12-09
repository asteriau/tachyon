import QtQuick
import Quickshell
import qs.common
import qs.bar
import qs.core
import qs.osd
import qs.services
import "bar/bar.js" as B

ShellRoot {
    Shortcuts {}
    Ipc {}

    Osd {}

    Variants {
        model: Screens.list.filter(s => B.onScreen(s.name, Config.options.barSome, Config.options.barMons))

        Bar {}
    }

    Component.onCompleted: {
        void Config.options;
        void Theme.c;
    }
}
