import QtQuick

// One square that unfolds from its neighbour.
//
// hinge: the edge it hangs from. "stretch" slides out of the tile instead.
// step:  its place in the queue. Lower opens first and closes last.
Item {
    id: root

    required property Section section
    property int step: 0
    property string hinge: "top"

    // 0 folded away, 1 flat. Goes slightly past 1 on the way in.
    property real fold: 0
    // 0 to 1 once the block has landed. Levels use this to fill up.
    property real landed: 0

    // Keeps a block folded while its section is open, so its contents can be swapped
    property bool held: false
    // Unfolds a block on its own, while the rest of its section stays closed
    property bool pop: false

    default property alias content: body.data

    readonly property bool shown: (section.open || pop) && !held
    readonly property bool stretches: hinge === "stretch"
    readonly property bool vertical: hinge === "top" || hinge === "bottom"
    readonly property int closeWait: Math.max(0, section.steps - step) * Theme.closeStep

    visible: fold > 0
    enabled: shown

    // Smooth edges while it swings, sharp text once it's flat
    antialiasing: true
    layer.enabled: !stretches && fold > 0 && fold !== 1
    layer.smooth: true
    layer.samples: 4

    function sync(): void {
        if (shown) {
            closing.stop();
            opening.restart();
        } else {
            opening.stop();
            closing.restart();
        }
    }

    onShownChanged: sync()
    // Blocks can turn up while the section is already open, like a new app playing sound
    Component.onCompleted: if (shown) sync()

    Item {
        id: clipper

        width: parent.width
        height: root.stretches ? parent.height * Math.min(1, root.fold) : parent.height
        clip: root.stretches

        Item {
            id: body
            width: root.width
            height: root.height
        }
    }

    // Swaps sides when its section opens the other way
    readonly property string side: !section.mirrored ? hinge : ({ left: "right", right: "left" })[hinge] ?? hinge

    transform: [
        Rotation {
            origin.x: root.side === "right" ? root.width : root.side === "left" ? 0 : root.width / 2
            origin.y: root.side === "bottom" ? root.height : root.side === "top" ? 0 : root.height / 2
            axis {
                x: root.vertical ? 1 : 0
                y: root.vertical ? 0 : 1
                z: 0
            }
            angle: root.stretches ? 0 : (1 - root.fold) * (root.side === "top" || root.side === "right" ? -90 : 90)
        },
        Translate {
            x: root.section.mirrored ? root.section.width - root.width - 2 * root.x : root.section.slide
        }
    ]

    ParallelAnimation {
        id: opening

        SequentialAnimation {
            PauseAnimation { duration: root.stretches ? 0 : 60 * Theme.pace + root.step * Theme.openStep }
            NumberAnimation {
                target: root
                property: "fold"
                to: 1
                duration: root.stretches ? Theme.stretchTime : Theme.swingTime
                easing.type: Easing.BezierSpline
                easing.bezierCurve: root.stretches ? Theme.outCurve : Theme.swingCurve
            }
        }
        SequentialAnimation {
            PauseAnimation { duration: 180 * Theme.pace + root.step * Theme.openStep }
            NumberAnimation {
                target: root
                property: "landed"
                to: 1
                duration: Theme.fillTime
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.outCurve
            }
        }
    }

    SequentialAnimation {
        id: closing

        PauseAnimation { duration: root.closeWait }
        NumberAnimation {
            target: root
            property: "fold"
            to: 0
            duration: Theme.closeTime
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.inCurve
        }
        PropertyAction { target: root; property: "landed"; value: 0 }
    }
}
