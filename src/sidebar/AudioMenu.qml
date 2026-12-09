import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs.services

Column {
    id: root

    property bool input: false
    readonly property PwNode main: input ? Audio.source : Audio.sink
    readonly property var devices: Pipewire.nodes.values.filter(n => n.audio && !n.isStream && n.isSink === !root.input)
    readonly property var apps: Pipewire.nodes.values.filter(n => n.audio && n.isStream && n.isSink === root.input)

    width: parent?.width ?? 380

    PwObjectTracker {
        objects: root.devices.concat(root.apps)
    }

    function appName(n: PwNode): string {
        const p = n.properties;
        return p["application.name"] || n.nickname || n.description || n.name;
    }

    function appIcon(n: PwNode): string {
        const p = n.properties;
        const e = DesktopEntries.heuristicLookup(p["application.process.binary"] || p["application.name"] || "");
        const i = p["application.icon-name"] || e?.icon || "";
        return i ? Quickshell.iconPath(i, true) : "";
    }

    function deviceIcon(n: PwNode): string {
        const s = ((n.properties["device.form-factor"] || "") + " " + (n.properties["device.icon-name"] || "") + " " + n.description).toLowerCase();
        if (root.input)
            return /usb|external|yeti|webcam/.test(s) ? "mic_external_on" : "mic";
        if (/headphone|headset|bluez/.test(s))
            return "headphones";
        if (/hdmi|displayport|monitor/.test(s))
            return "computer";
        return "speaker";
    }

    Level {
        visible: root.main?.audio != null
        glyph: root.input ? (root.main?.audio?.muted ? "mic_off" : "mic") : (root.main?.audio?.muted ? "volume_off" : "volume_up")
        value: root.main?.audio?.volume ?? 0
        muted: root.main?.audio?.muted ?? false
        onMoved: v => {
            if (!root.main?.audio)
                return;
            root.main.audio.muted = false;
            if (root.input)
                root.main.audio.volume = v;
            else
                Audio.step(v - root.main.audio.volume);
        }
        onMute: if (root.main?.audio) root.main.audio.muted = !root.main.audio.muted
    }

    Caption {
        first: root.main?.audio == null
        text: root.input ? "Input" : "Output"
    }

    Repeater {
        model: root.devices

        Choice {
            required property PwNode modelData
            glyph: root.deviceIcon(modelData)
            name: modelData.description || modelData.nickname || modelData.name
            checked: modelData === root.main
            onPicked: {
                if (root.input)
                    Pipewire.preferredDefaultAudioSource = modelData;
                else
                    Pipewire.preferredDefaultAudioSink = modelData;
            }
        }
    }

    Caption {
        visible: root.apps.length > 0
        text: "Apps"
    }

    Repeater {
        model: root.apps

        Level {
            required property PwNode modelData
            image: root.appIcon(modelData)
            glyph: "graphic_eq"
            name: root.appName(modelData)
            value: modelData.audio?.volume ?? 0
            muted: modelData.audio?.muted ?? false
            onMoved: v => {
                if (modelData.audio)
                    modelData.audio.volume = v;
            }
            onMute: if (modelData.audio) modelData.audio.muted = !modelData.audio.muted
        }
    }
}
