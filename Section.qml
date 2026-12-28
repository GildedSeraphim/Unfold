import QtQuick

// A bar tile plus everything that unfolds from it.
//
// Put the tile's face in `face`, and Blocks inside the section.
// Blocks are positioned from the tile's top left corner.
Item {
    id: root

    required property HoverGate gate
    required property string key

    property color color: Theme.blue
    property bool lit: true
    property int steps: 4

    // How far the open blocks reach, from the tile's top left corner
    property int spanLeft: 0
    property int spanWidth: width
    property int spanHeight: height

    // The space blocks take up when they've popped out on their own
    property int popWidth: 0
    property int popHeight: 0

    readonly property bool open: gate.open === key
    default property alias blocks: area.data
    property alias face: faceSlot.data

    signal clicked
    signal scrolled(steps: real)

    height: Theme.tile
    z: open ? 2 : 1

    // Folds up while the screen's locked, and back down in a wave from the left
    property real folded: 0
    readonly property bool away: Locker.away
    onAwayChanged: {
        returning.stop();
        if (away)
            folded = 1;
        else
            returning.start();
    }
    SequentialAnimation {
        id: returning
        PauseAnimation { duration: 60 * Theme.pace + root.mapToItem(null, 0, 0).x / 5 * Theme.pace }
        NumberAnimation {
            target: root
            property: "folded"
            to: 0
            duration: Theme.swingTime
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.swingCurve
        }
    }
    transform: Rotation {
        origin.x: root.width / 2
        axis { x: 1; y: 0; z: 0 }
        angle: root.folded * -90
    }

    readonly property bool hovered: tileHover.hovered || dropHover.hovered
    onHoveredChanged: hovered ? gate.enter(key) : gate.leave(key)

    // Everything below the tile. Its gaps count as hovered too, so crossing one
    // doesn't close anything. It starts under the bar, so it never covers other tiles.
    Item {
        id: drop

        x: root.spanLeft
        y: root.height
        width: root.open ? root.spanWidth : 0
        height: root.open ? root.spanHeight - root.height : 0

        HoverHandler { id: dropHover }

        Item {
            id: area
            x: -drop.x
            y: -drop.y
            width: root.width
            height: root.height
        }
    }

    Item {
        anchors.fill: parent

        HoverHandler { id: tileHover }

        Rectangle {
            anchors.fill: parent
            color: Theme.smoke
        }

        Item {
            id: faceSlot
            anchors.fill: parent
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.clicked()
            onWheel: wheel => root.scrolled(wheel.angleDelta.y / 120)
        }
    }
}
