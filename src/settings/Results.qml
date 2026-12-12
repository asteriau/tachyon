import QtQuick
import qs.common
import qs.widgets
import "pages.js" as P

Column {
    id: root

    property string term: ""
    property var found: ({})
    property int count: 0
    property string firstKey: ""

    function refirst(): void {
        for (let i = 0; i < groups.count; i++)
            if (!groups.get(i).gone) {
                firstKey = groups.get(i).key;
                return;
            }
        firstKey = "";
    }

    function sync(t: string, animate: bool): void {
        const res = P.results(t);
        const map = {};
        let n = 0;
        res.forEach(g => g.rows.forEach(r => {
                map[r.key] = r;
                n++;
            }));
        found = Object.assign({}, found, map);
        term = t;
        count = n;
        const fresh = g => ({
                key: g.key,
                title: g.title,
                page: g.page,
                gone: false,
                fresh: !animate,
                rows: g.rows.map(r => ({
                            key: r.key,
                            gone: false,
                            fresh: true
                        }))
            });
        if (!animate) {
            groups.clear();
            res.forEach(g => groups.append(fresh(g)));
        } else {
            P.syncKeys(groups, res.map(g => g.key), k => fresh(res.find(g => g.key === k)));
            res.forEach(g => {
                const i = P.findKey(groups, g.key, false);
                P.syncKeys(groups.get(i).rows, g.rows.map(r => r.key), k => ({
                            key: k,
                            gone: false,
                            fresh: false
                        }));
            });
        }
        refirst();
    }

    width: parent?.width ?? 0

    ListModel {
        id: groups
    }

    component Fold: Item {
        id: fold

        required property bool gone
        required property bool fresh
        property Item body
        property real shown: fresh ? 1 : 0
        signal folded

        width: parent?.width ?? 0
        height: body ? body.height * shown : 0
        opacity: shown
        clip: shown < 1
        Component.onCompleted: if (!fresh && !gone)
            grow.start()
        onGoneChanged: {
            shrink.stop();
            grow.stop();
            (gone ? shrink : grow).start();
        }

        NumberAnimation {
            id: grow
            target: fold
            property: "shown"
            to: 1
            duration: 300
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curves.spatial
        }

        NumberAnimation {
            id: shrink
            target: fold
            property: "shown"
            to: 0
            duration: 260
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curves.spatial
            onFinished: if (fold.gone)
                fold.folded()
        }
    }

    Repeater {
        model: groups

        Fold {
            id: grp

            required property string key
            required property string title
            required property string page
            required property var rows
            required property int index

            body: inner
            onFolded: {
                groups.remove(index);
                root.refirst();
            }

            Column {
                id: inner
                width: parent.width

                Item {
                    width: parent.width
                    height: head.height + pad
                    property real pad: root.firstKey === grp.key ? 6 : 44
                    Behavior on pad {
                        NumberAnimation {
                            duration: 300
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: Theme.curves.spatial
                        }
                    }

                    Row {
                        id: head
                        x: 14
                        anchors.bottom: parent.bottom
                        bottomPadding: 4
                        spacing: 8

                        Label {
                            id: big
                            size: 15
                            weight: 560
                            text: grp.title
                            color: Look.c.fg
                        }

                        Label {
                            y: big.baselineOffset - baselineOffset
                            size: 12
                            text: "in " + grp.page
                            color: Look.c.fg3
                        }
                    }
                }

                Rectangle {
                    x: 6
                    width: parent.width - 6
                    height: list.height + 8
                    radius: 12
                    color: Look.c.el1

                    Column {
                        id: list
                        x: 4
                        y: 4
                        width: parent.width - 8

                        Repeater {
                            model: grp.rows

                            Fold {
                                id: one

                                required property string key
                                required property int index

                                body: row
                                onFolded: grp.rows.remove(index)

                                SetRow {
                                    id: row
                                    row: root.found[one.key].row
                                    term: root.term
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
