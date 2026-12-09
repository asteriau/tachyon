import QtQuick
import Quickshell
import qs.common
import qs.core

ShellRoot {
    Shortcuts {}
    Ipc {}

    Component.onCompleted: {
        void Config.options;
        void Theme.c;
    }
}
