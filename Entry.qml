import QtQuick

// One row in a list: a square with an icon, a name, and a short note.
Block {
    id: root

    property string icon
    // 0 to 4 draws signal bars instead of the icon
    property int bars: -1
    property string label
    property string note
    property string noteIcon
    property color color: Theme.green
    // Colours the icon's square even when the row isn't on
    property color iconColor: "transparent"
    property bool on: false
    property bool busy: false
    property bool pressable: true

    // Anything put inside replaces the name and note
    property alias field: fieldSlot.data
    property bool showField: false

    // Sits over the row's background, under its words
    property alias overlay: overlaySlot.data

    property color ink: on ? Theme.ink : Theme.paper

    signal pressed

    height: Theme.tile

    Rectangle {
        anchors.fill: parent
        color: Theme.smoke
    }
    Rectangle {
        anchors.fill: parent
        color: root.on ? root.color : Qt.alpha(root.color, 0)
        Behavior on color { ColorAnimation { duration: 160 * Theme.pace } }
    }
    Rectangle {
        width: Theme.tile
        height: Theme.tile
        color: root.busy ? root.color : Qt.alpha(Theme.paper, 0.2)
        visible: !root.on

        // Blinks while it's working on it
        SequentialAnimation on opacity {
            running: root.busy && root.shown
            loops: Animation.Infinite
            alwaysRunToEnd: true
            NumberAnimation { to: 0.25; duration: 350 }
            NumberAnimation { to: 1; duration: 350 }
        }
    }
    Item {
        id: overlaySlot
        anchors.fill: parent
    }
    Rectangle {
        width: Theme.tile
        height: Theme.tile
        color: root.iconColor
    }
    Icon {
        x: 10
        y: 10
        name: root.icon
        visible: root.bars < 0
        color: root.iconColor.a > 0 ? Theme.ink : root.ink
    }
    Row {
        x: 10
        visible: root.bars >= 0
        height: 30
        spacing: 2
        Repeater {
            model: 4
            Rectangle {
                required property int index
                width: 3.5
                height: 5 + index * 4
                anchors.bottom: parent.bottom
                color: root.ink
                opacity: index < root.bars ? 1 : 0.3
            }
        }
    }
    MouseArea {
        anchors.fill: parent
        enabled: root.pressable && !root.showField
        cursorShape: Qt.PointingHandCursor
        onClicked: root.pressed()
    }
    Label {
        x: 50
        width: parent.width - x - 12 - (noteLabel.visible ? noteLabel.width + 8 : 0) - (noteGlyph.visible ? 24 : 0)
        height: parent.height
        visible: !root.showField
        verticalAlignment: Text.AlignVCenter
        text: root.label
        color: root.ink
        font.pixelSize: 16
        elide: Text.ElideRight
    }
    Label {
        id: noteLabel
        anchors.right: parent.right
        anchors.rightMargin: 12
        height: parent.height
        visible: root.note !== "" && !root.showField
        verticalAlignment: Text.AlignVCenter
        text: root.note
        color: root.ink
        font.pixelSize: 14
    }
    Icon {
        id: noteGlyph
        anchors.right: parent.right
        anchors.rightMargin: 12
        y: 12
        size: 16
        visible: root.noteIcon !== "" && root.note === "" && !root.showField
        name: root.noteIcon
        color: root.ink
    }
    Item {
        id: fieldSlot
        x: 50
        width: parent.width - x - 12
        height: parent.height
        visible: root.showField
    }
}
