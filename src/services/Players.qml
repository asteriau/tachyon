pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Mpris

Singleton {
    id: root

    property MprisPlayer recent: null
    readonly property MprisPlayer active: {
        const all = Mpris.players.values;
        const playing = all.find(p => p.isPlaying);
        if (playing)
            return playing;
        return all.indexOf(recent) !== -1 ? recent : all[0] ?? null;
    }

    onActiveChanged: if (active?.isPlaying) recent = active

    Instantiator {
        model: Mpris.players
        delegate: Connections {
            required property MprisPlayer modelData
            target: modelData
            function onIsPlayingChanged() {
                if (modelData.isPlaying)
                    root.recent = modelData;
            }
        }
    }
}
