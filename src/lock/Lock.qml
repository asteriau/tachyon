import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam
import Quickshell.Wayland
import qs.common
import qs.core

Scope {
    id: root

    property bool held: false
    property bool shown: false
    property bool boot: false
    property string text: ""
    property bool bad: false
    property bool busy: false
    property bool caps: false
    property bool resting: false
    property int added: 0
    property int shakes: 0
    property string tried: ""

    function begin(fromBoot: bool): void {
        text = "";
        bad = false;
        busy = false;
        resting = false;
        boot = fromBoot;
        held = true;
        shown = true;
        rest.restart();
    }

    function finish(): void {
        shown = false;
        release.restart();
    }

    function submit(): void {
        if (busy || !text.length || !shown)
            return;
        busy = true;
        tried = text;
        if (!pam.start()) {
            busy = false;
            fail();
        }
    }

    function fail(): void {
        text = "";
        bad = true;
        busy = false;
        shakes++;
    }

    function key(e: var): void {
        poke();
        if (e.key === Qt.Key_CapsLock) {
            caps = !caps;
            return;
        }
        const ch = e.text;
        if (ch.length === 1 && ch.toLowerCase() !== ch.toUpperCase()) {
            const shift = (e.modifiers & Qt.ShiftModifier) !== 0;
            caps = (ch === ch.toUpperCase()) !== shift;
        }
        if (busy)
            return;
        if (e.key === Qt.Key_Escape)
            text = "";
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter)
            submit();
        else if (e.key === Qt.Key_Backspace) {
            text = (e.modifiers & Qt.ControlModifier) ? "" : text.slice(0, -1);
            added = 0;
        } else if (ch.length && ch.charCodeAt(0) >= 32 && !(e.modifiers & (Qt.ControlModifier | Qt.MetaModifier | Qt.AltModifier))) {
            added = text.length + 1;
            text += ch;
            bad = false;
        }
    }

    function poke(): void {
        if (resting)
            resting = false;
        if (held)
            rest.restart();
    }

    Timer {
        id: rest
        interval: 30000
        onTriggered: if (root.shown) root.resting = true
    }

    Timer {
        id: release
        interval: 470
        onTriggered: {
            root.held = false;
            ShellState.lock = false;
        }
    }

    Connections {
        target: ShellState
        function onLockChanged() {
            if (ShellState.lock && !root.held)
                root.begin(false);
        }
    }

    PersistentProperties {
        id: once
        reloadableId: "tachyon-lock"
        property bool booted: false
    }

    Component.onCompleted: {
        const sig = (Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE") || "").split("_");
        const since = Date.now() / 1000 - Number(sig[1] || 0);
        const fresh = !once.booted && since >= 0 && since < 90;
        once.booted = true;
        if (fresh && Config.options.lockBoot) {
            ShellState.lock = true;
            begin(true);
        } else if (ShellState.lock) {
            begin(false);
        }
    }

    PamContext {
        id: pam
        config: "login"
        user: Quickshell.env("USER") || ""

        onResponseRequiredChanged: {
            if (responseRequired) {
                respond(root.tried);
            }
        }

        onCompleted: result => {
            if (result === PamResult.Success) {
                if (Config.options.keyring)
                    keyring.running = true;
                else
                    root.tried = "";
                root.busy = false;
                root.finish();
            } else {
                root.tried = "";
                root.fail();
            }
        }

        onError: root.fail()
    }

    Process {
        id: keyring
        command: ["sh", "-c", "command -v gnome-keyring-daemon >/dev/null || exit 0; exec gnome-keyring-daemon --unlock >/dev/null"]
        stdinEnabled: true
        onStarted: {
            write(root.tried);
            root.tried = "";
            stdinEnabled = false;
        }
        onExited: stdinEnabled = true
    }

    WlSessionLock {
        locked: root.held

        WlSessionLockSurface {
            color: "black"

            LockView {
                anchors.fill: parent
                lock: root
            }
        }
    }
}
