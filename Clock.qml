import Quickshell
import QtQuick

Section {
    id: root

    readonly property date now: clock.date
    readonly property int pitch: Theme.tile + Theme.gap

    // Months away from this one. `offset` is where you're heading,
    // `shownOffset` is what the squares say, and catches up while they're folded.
    property int offset: 0
    property int shownOffset: 0
    property bool turning: false

    readonly property date month: new Date(now.getFullYear(), now.getMonth() + shownOffset, 1)
    // Monday first
    readonly property int lead: (month.getDay() + 6) % 7
    readonly property int days: new Date(month.getFullYear(), month.getMonth() + 1, 0).getDate()
    readonly property int today: shownOffset === 0 ? now.getDate() : 0

    function turn(by: int): void {
        go(offset + by);
    }

    function go(to: int): void {
        if (to === offset)
            return;
        offset = to;
        turning = true;
        swap.restart();
    }

    function week(day: date): int {
        // The ISO week is the one its Thursday falls in
        const thursday = new Date(day.getFullYear(), day.getMonth(), day.getDate() + 3 - (day.getDay() + 6) % 7);
        const first = new Date(thursday.getFullYear(), 0, 4);
        return 1 + Math.round(((thursday - first) / 86400000 - 3 + (first.getDay() + 6) % 7) / 7);
    }

    key: "clock"
    width: 184
    steps: 11
    spanWidth: 520
    spanHeight: 376

    // Always open on the current month
    onOpenChanged: {
        if (open) {
            swap.stop();
            turning = false;
            offset = 0;
            shownOffset = 0;
        }
    }
    onClicked: go(0)
    onScrolled: steps => wheel.roll(steps)

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    // Swap the numbers once the squares have folded away
    Timer {
        id: swap
        interval: Theme.closeTime + root.steps * Theme.closeStep + 20
        onTriggered: {
            root.shownOffset = root.offset;
            root.turning = false;
        }
    }

    // Touchpads send lots of tiny steps, so add them up into whole months
    QtObject {
        id: wheel
        property real sum: 0

        function roll(steps: real): void {
            sum += steps;
            const whole = Math.trunc(sum);
            if (whole !== 0) {
                sum -= whole;
                root.turn(-whole);
            }
        }
    }

    face: [
        Rectangle {
            anchors.fill: parent
            color: "transparent"
            border.width: Theme.stroke
            border.color: Theme.paper
        },
        Rectangle {
            width: parent.width
            height: root.open ? parent.height : 0
            color: Theme.paper
            Behavior on height {
                NumberAnimation { duration: 120 * Theme.pace; easing.type: Easing.OutQuad }
            }
        },
        Label {
            anchors.centerIn: parent
            text: Qt.formatDateTime(root.now, "ddd d  HH:mm")
            color: root.open ? Theme.ink : Theme.paper
        }
    ]

    MouseArea {
        x: root.width + Theme.gap
        y: Theme.tile
        width: 328
        height: root.spanHeight - Theme.tile
        enabled: root.open
        onWheel: event => wheel.roll(event.angleDelta.y / 120)
    }

    // Today, always
    Block {
        section: root
        hinge: "stretch"
        y: Theme.tile
        width: root.width
        height: 144

        Rectangle {
            anchors.fill: parent
            color: Theme.paper
        }
        Label {
            x: 14
            y: -4
            text: root.now.getDate()
            color: Theme.ink
            font.pixelSize: 108
            font.letterSpacing: -4
            weight: 700
        }
        Label {
            x: 18
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 10
            text: Qt.formatDate(root.now, "MMMM")
            color: Theme.ink
        }
    }

    // The month on show
    Block {
        section: root
        step: 2
        y: 4 * root.pitch
        width: root.width
        height: Theme.tile

        Rectangle {
            anchors.fill: parent
            color: Theme.smoke
        }
        Label {
            anchors.centerIn: parent
            text: Qt.formatDate(root.month, "MMMM yyyy")
        }
    }

    component Button: Block {
        id: button
        property string icon
        property string label
        property bool on: false
        signal pressed

        section: root
        step: 3
        y: 5 * root.pitch
        width: Theme.tile
        height: Theme.tile

        Rectangle {
            anchors.fill: parent
            color: button.on ? Theme.orange : Theme.smoke
            border.width: button.on ? 0 : Theme.stroke
            border.color: Theme.idle
            Behavior on color { ColorAnimation { duration: 120 * Theme.pace } }
        }
        Icon {
            anchors.centerIn: parent
            name: button.icon
            visible: button.icon !== ""
        }
        Label {
            anchors.centerIn: parent
            text: button.label
            color: button.on ? Theme.ink : Theme.paper
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: button.pressed()
        }
    }

    Button {
        icon: "previous"
        onPressed: root.turn(-1)
    }
    Button {
        x: root.pitch
        width: 88
        label: "Today"
        on: root.offset === 0
        onPressed: root.go(0)
    }
    Button {
        x: 3 * root.pitch
        icon: "next"
        onPressed: root.turn(1)
    }

    Block {
        section: root
        step: 4
        y: 6 * root.pitch
        width: root.width
        height: Theme.tile

        Rectangle {
            anchors.fill: parent
            color: Theme.smoke
        }
        Label {
            anchors.centerIn: parent
            text: "Week " + root.week(root.now)
        }
    }

    Repeater {
        model: ["M", "T", "W", "T", "F", "S", "S"]

        Block {
            id: heading
            required property string modelData
            required property int index

            section: root
            hinge: "left"
            step: 1 + Math.floor(index / 2)
            x: root.width + Theme.gap + index * root.pitch
            y: root.pitch
            width: Theme.tile
            height: Theme.tile

            Rectangle {
                anchors.fill: parent
                color: Theme.smoke
            }
            Label {
                anchors.centerIn: parent
                text: heading.modelData
                color: Theme.yellow
            }
        }
    }

    // Six weeks of squares, rippling out from the corner nearest the date
    Repeater {
        model: 42

        Block {
            id: cell
            required property int index
            readonly property int row: Math.floor(index / 7)
            readonly property int column: index % 7
            readonly property int day: index - root.lead + 1
            readonly property bool real: day >= 1 && day <= root.days
            readonly property bool isToday: real && day === root.today
            readonly property bool ahead: root.shownOffset > 0 || (root.shownOffset === 0 && day > root.today)

            section: root
            held: root.turning || !real
            step: 2 + Math.floor((row * 2 + column) / 2)
            x: root.width + Theme.gap + column * root.pitch
            y: (row + 2) * root.pitch
            width: Theme.tile
            height: Theme.tile

            Rectangle {
                anchors.fill: parent
                color: cell.isToday ? Theme.orange : Theme.smoke
            }
            // Days still to come are a shade lighter
            Rectangle {
                anchors.fill: parent
                visible: cell.ahead && !cell.isToday
                color: Qt.alpha(Theme.paper, 0.16)
            }
            Label {
                anchors.centerIn: parent
                text: cell.real ? cell.day : ""
                color: cell.isToday ? Theme.ink : Theme.paper
                weight: cell.isToday ? 700 : 600
            }
        }
    }
}
