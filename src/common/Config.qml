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
        apply(D.validate(raw));
        file.setText(JSON.stringify(options, null, 2) + "\n");
    }

    function apply(next: var): void {
        const prev = options;
        options = next;
        for (const k in next)
            if (JSON.stringify(prev[k]) !== JSON.stringify(next[k]))
                changed(k);
    }

    function parse(): void {
        let raw;
        try {
            raw = JSON.parse(file.text());
        } catch (e) {
            console.warn("tachyon: " + Paths.configFile + " isn't valid JSON, ignoring it: " + e.message);
            return;
        }
        apply(D.validate(raw));
    }

    FileView {
        id: file
        path: Paths.configFile
        watchChanges: true
        atomicWrites: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.parse()
        onLoadFailed: err => {
            if (err === FileViewError.FileNotFound)
                setText(JSON.stringify(root.options, null, 2) + "\n");
        }
        onSaved: {
            watchChanges = false;
            watchChanges = true;
        }
    }
}
