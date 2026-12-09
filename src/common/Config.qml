pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "defaults.js" as D

Singleton {
    id: root

    property var options: D.validate({})
    signal changed(string key)

    function set(key: string, value: var): void {
        if (!(key in D.schema))
            return;
        const raw = Object.assign({}, options);
        raw[key] = value;
        if (!apply(D.validate(raw)))
            return;
        const custom = {};
        for (const k in options)
            if (JSON.stringify(options[k]) !== JSON.stringify(D.schema[k].def))
                custom[k] = options[k];
        file.setText(JSON.stringify(custom, null, 2) + "\n");
    }

    function apply(next: var): bool {
        const prev = options;
        const diff = Object.keys(next).filter(k => JSON.stringify(prev[k]) !== JSON.stringify(next[k]));
        if (!diff.length)
            return false;
        options = next;
        for (const k of diff)
            changed(k);
        return true;
    }

    function parse(): void {
        const text = file.text();
        if (!text.trim())
            return;
        let raw;
        try {
            raw = JSON.parse(text);
        } catch (e) {
            console.warn("tachyon: " + Paths.configFile + " isn't valid JSON, ignoring it: " + e.message);
            return;
        }
        apply(D.validate(raw));
    }

    FileView {
        id: file
        path: Paths.configFile
        blockLoading: true
        watchChanges: true
        atomicWrites: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.parse()
        onLoadFailed: err => {
            if (err === FileViewError.FileNotFound)
                root.apply(D.validate({}));
        }
    }

    Component.onCompleted: parse()
}
