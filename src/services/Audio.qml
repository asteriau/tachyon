pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs.common
import "../bar/bar.js" as B

Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? true
    property real last: 0
    property bool armed: false

    function step(delta: real): void {
        const a = sink?.audio;
        if (!a)
            return;
        const o = Config.options;
        const d = o.earbang ? Math.sign(delta) * Math.min(Math.abs(delta), o.maxInc / 100) : delta;
        a.muted = false;
        a.volume = B.volumeAfter(a.volume, d, o.earbang, o.volLimit);
    }

    function guard(): void {
        const a = sink?.audio;
        if (!armed)
            return;
        if (!a || !Config.options.earbang) {
            last = volume;
            return;
        }
        const top = Config.options.volLimit / 100;
        const most = last + Config.options.maxInc / 100 + 0.001;
        const safe = Math.min(a.volume, top, Math.max(most, last));
        if (safe < a.volume - 0.001)
            a.volume = safe;
        last = Math.min(a.volume, top);
    }

    onVolumeChanged: guard()
    onSinkChanged: {
        armed = false;
        settle.restart();
    }

    Timer {
        id: settle
        interval: 500
        running: true
        onTriggered: {
            root.last = root.volume;
            root.armed = true;
        }
    }

    PwObjectTracker {
        objects: [root.sink, root.source]
    }
}
