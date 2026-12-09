import QtQuick

ListModel {
    function sync(keys: var): void {
        for (let i = count - 1; i >= 0; i--)
            if (keys.indexOf(get(i).key) === -1)
                remove(i);
        keys.forEach((k, i) => {
            let at = -1;
            for (let j = 0; j < count; j++)
                if (get(j).key === k) {
                    at = j;
                    break;
                }
            if (at === -1)
                insert(i, { key: k });
            else if (at !== i)
                move(at, i, 1);
        });
    }
}
