import Quickshell
import QtQuick

Section {
    id: root

    // Enough for five cards
    readonly property int room: 528
    readonly property int count: Notices.list.length

    // Scrolling goes a card at a time. This is the one at the top.
    property int first: 0
    // As far as it goes: the last few that fill the space
    readonly property int last: {
        let y = 48;
        for (let i = cards.count - 1; i >= 0; i--) {
            y += cards.itemAt(i)?.height ?? 0;
            if (y > room)
                return i + 1;
            y += Theme.gap;
        }
        return 0;
    }
    onLastChanged: first = Math.min(first, last)
    function scroll(by: int): void {
        first = Math.max(0, Math.min(last, first + by));
    }
    Roller {
        id: roller
        onStepped: by => root.scroll(-by)
    }
    onScrolled: steps => {
        if (open)
            roller.roll(steps);
    }

    // Each card's place, newest at the top, stopping when the space runs out
    readonly property var places: {
        const spots = [];
        let y = 48;
        for (let i = 0; i < cards.count; i++) {
            const card = cards.itemAt(i);
            if (!card)
                continue;
            spots.push(y);
            // Scrolled past
            if (open && i < first)
                continue;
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
            const bottom = (places[i] ?? 0) + (card?.height ?? 0);
            if (card?.pop && bottom <= room)
                deepest = Math.max(deepest, bottom);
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
    readonly property int listDepth: {
        let deepest = 0;
        for (let i = first; i < cards.count; i++) {
            const bottom = (places[i] ?? 0) + (cards.itemAt(i)?.height ?? 0);
            if (bottom <= room)
                deepest = Math.max(deepest, bottom);
        }
        return deepest;
    }
    readonly property int depth: Math.max(144 + 88, listDepth)
    property int reach: 232
    onDepthChanged: reach = open ? Math.max(reach, depth) : depth
    onOpenChanged: {
        first = 0;
        if (!open)
            reach = depth;
    }

    // Popups step aside while another section is open
    readonly property bool aside: gate.open !== "" && !open

    // Cards that have popped out need to be clickable while the bell is closed
    popWidth: popDepth > 0 && !aside ? 352 + width : 0
    popHeight: aside ? 0 : popDepth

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

    // Runs down to the lowest card, so you can see they come from the bell
    Stem {
        id: stem
        // Stays this long while it folds back up
        property int length: 144
        readonly property int wanted: root.open ? Math.max(144, root.listDepth - Theme.tile) : root.popDepth > 0 ? root.popDepth - Theme.tile : 0
        onWantedChanged: if (wanted > 0) length = wanted

        section: root
        pop: root.popDepth > 0 && !root.aside
        height: length
        color: Theme.violet
        on: root.count > 0 && !Notices.quiet
        Behavior on height {
            enabled: stem.fold > 0
            NumberAnimation { duration: 220 * Theme.pace; easing.type: Easing.OutCubic }
        }

        // Doubles as the scrollbar when there's more than fits
        Rectangle {
            readonly property real track: stem.height - 16
            anchors.horizontalCenter: parent.horizontalCenter
            width: 8
            height: Math.round(track * (root.count - root.last) / Math.max(1, root.count))
            y: 8 + Math.round((track - height) * root.first / Math.max(1, root.last))
            color: Theme.ink
            opacity: root.open && root.last > 0 ? 1 : 0
            Behavior on y { NumberAnimation { duration: 220 * Theme.pace; easing.type: Easing.OutCubic } }
            Behavior on opacity { NumberAnimation { duration: 160 * Theme.pace } }
        }
    }

    // Under the cards, so scrolling works anywhere over the list
    Item {
        x: root.spanLeft
        y: Theme.tile
        width: root.spanWidth
        height: root.reach - Theme.tile
        WheelHandler {
            enabled: root.open
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: event => roller.roll(event.angleDelta.y / 120)
        }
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
            // Older ones wait their turn below the fold, and ones scrolled past fold away
            held: leaving || root.aside || root.open && index < root.first || y + height > root.room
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
