import Quickshell
import QtQuick

Section {
    id: root

    readonly property int room: 384
    readonly property int count: Notices.list.length

    // Each card's place, newest at the top, stopping when the space runs out
    readonly property var places: {
        const spots = [];
        let y = 48;
        for (let i = 0; i < cards.count; i++) {
            const card = cards.itemAt(i);
            if (!card)
                continue;
            spots.push(y);
            // On their own, only the ones that popped out take up space
            const counts = !card.leaving && (open || card.pop);
            y += counts ? card.height + Theme.gap : 0;
        }
        return spots;
    }
    readonly property int popDepth: {
        let deepest = 0;
        for (let i = 0; i < cards.count; i++) {
            const card = cards.itemAt(i);
            if (card?.pop)
                deepest = Math.max(deepest, (places[i] ?? 0) + card.height);
        }
        return deepest;
    }

    key: "bell"
    width: Theme.tile
    steps: 5
    spanLeft: -352
    spanWidth: 552
    spanHeight: reach

    // The list can get longer while it's open, but not shorter. Otherwise clearing
    // a card could pull the list out from under the mouse and close it.
    readonly property int depth: Math.max(144 + 88, Math.min(room, (places[count - 1] ?? 0) + (cards.itemAt(count - 1)?.height ?? 0)))
    property int reach: 232
    onDepthChanged: reach = open ? Math.max(reach, depth) : depth
    onOpenChanged: if (!open) reach = depth

    // Popups step aside while another section is open
    readonly property bool aside: gate.open !== "" && !open

    // Cards that have popped out need to be clickable while the bell is closed
    popWidth: popDepth > 0 && !aside ? 344 : 0
    popHeight: aside ? 0 : Math.min(popDepth, room)

    function clear(): void {
        for (let i = 0; i < cards.count; i++)
            cards.itemAt(i)?.dismiss(i * 45 * Theme.pace);
    }

    onClicked: Notices.quiet = !Notices.quiet

    Connections {
        target: Notices
        function onArrived(notice: var): void {
            // The card is made just after this, so wait for it
            Qt.callLater(() => {
                for (let i = 0; i < cards.count; i++) {
                    const card = cards.itemAt(i);
                    if (card?.notice === notice)
                        card.popUp();
                }
            });
        }
    }

    face: SwitchFace {
        section: root
        icon: Notices.quiet ? "moon" : "bell"
        color: Theme.violet
        on: root.count > 0 && !Notices.quiet
        pips: root.count
    }

    Stem {
        section: root
        height: 144
        color: Theme.violet
        on: root.count > 0 && !Notices.quiet
    }

    Entry {
        section: root
        hinge: "right"
        step: 1
        held: root.count > 0
        x: -256
        y: 48
        width: 248
        pressable: false
        icon: "bell"
        label: Notices.on ? "All caught up" : "Going to your other shell"
    }

    Repeater {
        id: cards
        model: ScriptModel { values: Notices.list }

        NoticeCard {
            required property var modelData
            required property int index

            section: root
            notice: modelData
            step: 1 + Math.min(index, 4)
            x: -352
            y: root.places[index] ?? 48
            // Older ones wait their turn below the fold
            held: leaving || root.aside || y + height > root.room
        }
    }

    component Square: Block {
        id: square
        property string icon
        property string label
        property bool on: false
        signal pressed

        section: root
        x: 48
        width: 152
        height: 88

        Rectangle {
            anchors.fill: parent
            color: square.on ? Theme.violet : Theme.smoke
            border.width: square.on ? 0 : Theme.stroke
            border.color: Theme.idle
            Behavior on color { ColorAnimation { duration: 160 * Theme.pace } }
        }
        Icon {
            x: 14
            y: 14
            size: 26
            name: square.icon
            color: square.on ? Theme.ink : Theme.paper
        }
        Label {
            x: 14
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 10
            text: square.label
            color: square.on ? Theme.ink : Theme.paper
            font.pixelSize: 16
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: square.pressed()
        }
    }

    Square {
        hinge: "left"
        step: 1
        y: 48
        icon: "moon"
        label: "Quiet"
        on: Notices.quiet
        onPressed: Notices.quiet = !Notices.quiet
    }
    Square {
        step: 2
        y: 144
        held: root.count === 0
        icon: "clear"
        label: root.count > 1 ? `Clear all ${root.count}` : "Clear"
        onPressed: root.clear()
    }
}
