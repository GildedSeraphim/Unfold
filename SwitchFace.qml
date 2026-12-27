import QtQuick

// The face of a tile that's simply on or off.
// Off stays grey even while hovered, so colour always means on.
Item {
    id: root

    required property Section section
    property string icon
    property color color: Theme.green
    property bool on: false

    anchors.fill: parent

    Rectangle {
        anchors.fill: parent
        color: root.on ? root.color : Qt.alpha(root.color, 0)
        border.width: root.on ? 0 : Theme.stroke
        border.color: Theme.idle
        Behavior on color { ColorAnimation { duration: 160 * Theme.pace } }
    }
    Rectangle {
        width: parent.width
        height: root.section.open && !root.on ? parent.height : 0
        color: Theme.idle
        Behavior on height {
            NumberAnimation { duration: 120 * Theme.pace; easing.type: Easing.OutQuad }
        }
    }
    Icon {
        anchors.centerIn: parent
        name: root.icon
        color: root.on ? Theme.ink : Theme.paper
    }
}
