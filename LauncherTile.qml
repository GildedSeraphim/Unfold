import Quickshell
import QtQuick

// Your apps, biggest first. Type and they reshuffle around the best match.
Section {
    id: root

    property string query: ""
    property int page: 0
    property int at: 0
    property string armed: ""

    readonly property bool searching: query.trim() !== ""
    readonly property var special: Launch.special(query)
    readonly property int pages: Math.max(1, 1 + Math.ceil((Launch.ranked.length - mosaic.length) / list.length))

    // Places are [x, y, wide, tall] in 48px steps
    readonly property var mosaic: [[0, 0, 4, 4], [4, 0, 3, 2], [7, 0, 3, 2], [4, 2, 2, 2], [6, 2, 2, 2], [8, 2, 2, 2], [0, 4, 2, 2], [2, 4, 2, 2], [4, 4, 2, 2], [6, 4, 2, 2], [8, 4, 2, 2], ...Array.from({ length: 10 }, (_, i) => [i, 6, 1, 1])]
    readonly property var matches: [[0, 0, 4, 4], [4, 0, 3, 2], [7, 0, 3, 2], [4, 2, 3, 2], [7, 2, 3, 2], [0, 4, 2, 2], [2, 4, 2, 2], [4, 4, 2, 2], [6, 4, 2, 2], [8, 4, 2, 2]]
    // Later pages, for everything else
    readonly property var list: Array.from({ length: 14 }, (_, i) => [(i % 2) * 5, Math.floor(i / 2), 5, 1])

    readonly property var places: searching ? matches : page === 0 ? mosaic : list
    readonly property var found: {
        if (query.trim().startsWith(">"))
            return special ? [special] : [];
        if (searching)
            return [...(special ? [special] : []), ...Launch.search(query)].slice(0, matches.length);
        if (page === 0)
            return Launch.ranked.slice(0, mosaic.length);
        const from = mosaic.length + (page - 1) * list.length;
        return Launch.ranked.slice(from, from + list.length);
    }
    readonly property var slots: {
        const where = {};
        found.forEach((item, i) => where[item.key] = i);
        return where;
    }
    readonly property var current: found[Math.min(at, found.length - 1)] ?? null

    key: "menu"
    width: Theme.tile
    steps: 12
    spanWidth: 472
    spanHeight: 424

    onQueryChanged: {
        at = 0;
        page = 0;
        armed = "";
        // Once you've typed, moving the mouse away won't close it
        if (open && query !== "") {
            summoned = true;
            gate.pinned = true;
        }
    }
    onAtChanged: armed = ""

    // Being used from the keyboard, so it stays until you're done with it
    property bool summoned: false
    function toggle(): void {
        if (open && gate.pinned) {
            close();
            return;
        }
        summoned = true;
        gate.show(key);
    }
    function close(): void {
        gate.shut();
    }
    onOpenChanged: {
        if (open) {
            input.forceActiveFocus();
            return;
        }
        summoned = false;
        gate.pinned = false;
        clearing.restart();
    }
    // Wait for it to fold up before putting everything back
    Timer {
        id: clearing
        interval: 260 * Theme.pace
        onTriggered: {
            if (root.open)
                return;
            input.text = "";
            root.page = 0;
            root.at = 0;
        }
    }
    onClicked: open ? close() : toggle()

    function run(item: var): void {
        if (!item)
            return;
        if (item.confirm && armed !== item.key) {
            armed = item.key;
            return;
        }
        close();
        Launch.run(item);
    }

    function turn(by: int): void {
        if (searching || page + by < 0 || page + by >= pages)
            return;
        page += by;
        at = 0;
    }

    // The nearest tile that way, preferring ones that line up
    function move(dx: int, dy: int): void {
        const from = places[Math.min(at, found.length - 1)];
        if (!from)
            return;
        let best = -1;
        let least = Infinity;
        for (let i = 0; i < found.length; i++) {
            const to = places[i];
            const along = dx !== 0 ? (dx > 0 ? to[0] - (from[0] + from[2]) : from[0] - (to[0] + to[2])) : (dy > 0 ? to[1] - (from[1] + from[3]) : from[1] - (to[1] + to[3]));
            if (along < 0)
                continue;
            const a = dx !== 0 ? 1 : 0;
            const apart = Math.max(0, to[a] - (from[a] + from[a + 2]) + 1, from[a] - (to[a] + to[a + 2]) + 1);
            const cost = along * 4 + apart * 6 + Math.abs(to[a] - from[a]) * 0.1;
            if (cost < least) {
                least = cost;
                best = i;
            }
        }
        if (best >= 0)
            at = best;
        else if (dy !== 0)
            turn(dy);
    }

    face: Item {
        anchors.fill: parent

        Rectangle {
            anchors.fill: parent
            color: "transparent"
            border.width: Theme.stroke
            border.color: Theme.violet
        }
        Rectangle {
            width: parent.width
            height: root.open ? parent.height : 0
            color: Theme.violet
            Behavior on height { NumberAnimation { duration: 120 * Theme.pace; easing.type: Easing.OutQuad } }
        }
        Icon {
            anchors.centerIn: parent
            name: "menu"
            color: root.open ? Theme.ink : Theme.paper
        }
    }

    Block {
        section: root
        hinge: "stretch"
        y: Theme.tile
        width: Theme.tile
        height: 48

        Rectangle {
            anchors.fill: parent
            color: Theme.violet
        }
        Icon {
            x: 10
            y: 18
            name: "find"
            color: Theme.ink
        }
    }
    Block {
        section: root
        hinge: "left"
        step: 1
        x: 48
        y: 48
        width: 424
        height: Theme.tile

        Rectangle {
            anchors.fill: parent
            color: Theme.smoke
        }
        TextInput {
            id: input
            x: 14
            width: parent.width - 28 - hint.width - 12
            height: parent.height
            verticalAlignment: TextInput.AlignVCenter
            color: Theme.paper
            selectionColor: Theme.violet
            selectedTextColor: Theme.ink
            font.family: Theme.font
            font.pixelSize: 18
            font.weight: 600
            font.variableAxes: Theme.variableFont ? ({ wght: 600 }) : ({})
            clip: true
            onTextChanged: root.query = text

            Keys.onPressed: event => {
                event.accepted = true;
                switch (event.key) {
                case Qt.Key_Left:
                    root.move(-1, 0);
                    break;
                case Qt.Key_Right:
                    root.move(1, 0);
                    break;
                case Qt.Key_Up:
                    root.move(0, -1);
                    break;
                case Qt.Key_Down:
                    root.move(0, 1);
                    break;
                case Qt.Key_PageUp:
                    root.turn(-1);
                    break;
                case Qt.Key_PageDown:
                    root.turn(1);
                    break;
                case Qt.Key_Return:
                case Qt.Key_Enter:
                    root.run(root.current);
                    break;
                case Qt.Key_Escape:
                    if (text !== "")
                        text = "";
                    else
                        root.close();
                    break;
                default:
                    event.accepted = false;
                }
            }
        }
        Label {
            x: 14
            height: parent.height
            verticalAlignment: Text.AlignVCenter
            visible: input.text === ""
            opacity: 0.7
            text: "Type to search"
        }
        // Names the tiles too small to have room for one
        Label {
            id: hint
            anchors.right: parent.right
            anchors.rightMargin: 14
            width: Math.min(implicitWidth, 200)
            height: parent.height
            verticalAlignment: Text.AlignVCenter
            text: root.searching ? (root.found.length === 0 ? "Nothing found" : "") : root.current?.name ?? ""
            font.pixelSize: 15
            elide: Text.ElideRight
        }
    }

    Item {
        width: root.spanWidth
        height: root.spanHeight

        WheelHandler {
            property real turned: 0
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: event => {
                turned += event.angleDelta.y;
                if (Math.abs(turned) >= 120) {
                    root.turn(turned > 0 ? -1 : 1);
                    turned = 0;
                }
            }
        }

        Repeater {
            model: Launch.everything

            Tile {}
        }
        // The answer to a sum, or a shell command
        Tile {
            modelData: root.special ?? { key: "special", name: "", icon: "", glyph: "calculator", color: Theme.yellow, verb: "" }
        }
    }

    component Tile: AppTile {
        id: tile
        required property var modelData
        readonly property int place: root.slots[modelData.key] ?? -1

        item: modelData
        section: root
        step: root.searching || root.page > 0 ? 0 : 2 + Math.min(8, Math.floor((last[0] + last[1] * 2) / 2))
        slot: place < 0 ? null : root.places[place]
        selected: place >= 0 && place === Math.min(root.at, root.found.length - 1)
        armed: root.armed === modelData.key
        searching: root.searching
        onPressed: {
            root.at = place;
            root.run(modelData);
        }
        onPointed: if (place >= 0) root.at = place
    }
}
