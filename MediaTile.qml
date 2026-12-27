import Quickshell
import QtQuick

Section {
    id: root

    readonly property var barColors: [Theme.pink, Theme.orange, Theme.yellow, Theme.green, Theme.blue, Theme.violet]

    // What the title says. It folds away, changes, and folds back.
    property string title: Media.title
    property string artist: Media.artist
    property bool turning: false
    readonly property string track: Media.title + "\n" + Media.artist

    key: "media"
    width: 184
    steps: 6
    spanWidth: 472
    spanHeight: Media.players.length > 1 ? 344 : 296

    onClicked: Media.player?.togglePlaying()
    onOpenChanged: Media.listening = open

    Component.onCompleted: {
        // Drop the bindings, so a new track can wait for the fold
        title = Media.title;
        artist = Media.artist;
    }
    onTrackChanged: {
        turning = true;
        swap.restart();
    }
    Timer {
        id: swap
        interval: Theme.closeTime + root.steps * Theme.closeStep + 20
        onTriggered: {
            root.title = Media.title;
            root.artist = Media.artist;
            root.turning = false;
        }
    }

    // Paused counts as off, so it drops back to a frame
    face: MeterFace {
        section: root
        icon: "music"
        text: Media.title
        value: Media.progress
        color: Theme.pink
        off: !Media.playing
    }

    Block {
        section: root
        hinge: "stretch"
        y: Theme.tile
        width: root.width
        height: 192

        Cover {
            anchors.fill: parent
            source: Media.art
        }
        MouseArea {
            anchors.fill: parent
            enabled: Media.player?.canRaise ?? false
            cursorShape: Qt.PointingHandCursor
            onClicked: Media.player.raise()
        }
    }

    component Control: Block {
        id: control
        property string icon
        property bool lit: false
        property bool usable: true
        signal pressed

        section: root
        y: 240
        width: 56
        height: 56

        Rectangle {
            anchors.fill: parent
            color: control.lit ? Theme.pink : press.containsPress ? Theme.idle : Theme.smoke
        }
        Icon {
            anchors.centerIn: parent
            size: 24
            name: control.icon
            color: control.lit ? Theme.ink : Theme.paper
            opacity: control.usable ? 1 : 0.3
        }
        MouseArea {
            id: press
            anchors.fill: parent
            enabled: control.usable
            cursorShape: Qt.PointingHandCursor
            onClicked: control.pressed()
        }
    }

    Control {
        step: 1
        icon: "back"
        usable: Media.player?.canGoPrevious ?? false
        onPressed: Media.player.previous()
    }
    Control {
        step: 2
        x: 64
        lit: true
        icon: Media.playing ? "pause" : "play"
        onPressed: Media.player?.togglePlaying()
    }
    Control {
        step: 3
        x: 128
        icon: "skip"
        usable: Media.player?.canGoNext ?? false
        onPressed: Media.player.next()
    }

    Block {
        section: root
        hinge: "left"
        step: 1
        held: root.turning
        x: 192
        y: 48
        width: 280
        height: 88

        Rectangle {
            anchors.fill: parent
            color: Theme.smoke
        }
        Label {
            x: 14
            y: 14
            width: parent.width - 28
            text: root.title
            font.pixelSize: 22
            weight: 700
            elide: Text.ElideRight
        }
        Label {
            x: 14
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 14
            width: parent.width - 28
            text: root.artist || Media.player?.identity || ""
            font.pixelSize: 16
            elide: Text.ElideRight
        }
    }

    // Drag to move through the track
    Block {
        id: seeker
        section: root
        step: 2
        x: 192
        y: 144
        width: 280
        height: Theme.tile

        readonly property bool known: Media.length > 0
        readonly property real shown: drag.pressed ? drag.at : Media.progress

        Rectangle {
            anchors.fill: parent
            color: Theme.smoke
        }
        Times { color: Theme.paper }
        Item {
            width: parent.width * seeker.shown * seeker.landed
            height: parent.height
            clip: true

            Rectangle {
                anchors.fill: parent
                color: Theme.pink
            }
            Times { color: Theme.ink }
        }

        component Times: Item {
            id: times
            property color color
            width: seeker.width
            height: seeker.height

            Label {
                x: 14
                height: parent.height
                verticalAlignment: Text.AlignVCenter
                text: seeker.known ? Media.clock(seeker.shown * Media.length) : "Live"
                color: times.color
                font.pixelSize: 16
            }
            Label {
                anchors.right: parent.right
                anchors.rightMargin: 14
                height: parent.height
                verticalAlignment: Text.AlignVCenter
                text: seeker.known ? Media.clock(Media.length) : ""
                color: times.color
                font.pixelSize: 16
            }
        }

        MouseArea {
            id: drag
            property real at: 0

            anchors.fill: parent
            enabled: seeker.known && (Media.player?.canSeek ?? false)
            cursorShape: Qt.SizeHorCursor
            preventStealing: true
            onPressed: mouse => at = Math.max(0, Math.min(1, mouse.x / width))
            onPositionChanged: mouse => at = Math.max(0, Math.min(1, mouse.x / width))
            onReleased: Media.seek(at)
        }
    }

    // Bass on the left, treble on the right
    Block {
        section: root
        step: 3
        x: 192
        y: 192
        width: 280
        height: 104

        Rectangle {
            anchors.fill: parent
            color: Theme.smoke
        }
        Row {
            x: 10
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 10
            height: 84
            spacing: 4
            visible: !Media.cavaMissing

            Repeater {
                model: Media.bars

                Rectangle {
                    required property int index
                    anchors.bottom: parent.bottom
                    width: 8
                    height: 4 + (Media.levels[index] ?? 0) * 80
                    color: root.barColors[Math.floor(index * 6 / Media.bars)]
                }
            }
        }
        Label {
            anchors.centerIn: parent
            visible: Media.cavaMissing
            text: "Install cava to see the bars"
            font.pixelSize: 16
        }
    }

    // Only when more than one app has something to play
    Repeater {
        model: ScriptModel { values: Media.players.length > 1 ? Media.players.slice(0, 9) : [] }

        Block {
            id: source
            required property var modelData
            required property int index
            readonly property bool current: modelData === Media.player

            section: root
            step: 4 + Math.min(index, 2)
            x: index * 48
            y: 304
            width: Theme.tile
            height: Theme.tile

            Rectangle {
                anchors.fill: parent
                color: source.current ? Theme.pink : Theme.smoke
                border.width: source.current ? 0 : Theme.stroke
                border.color: Theme.idle
                Behavior on color { ColorAnimation { duration: 120 * Theme.pace } }
            }
            Label {
                anchors.centerIn: parent
                text: (source.modelData?.identity ?? "?").charAt(0).toUpperCase()
                color: source.current ? Theme.ink : Theme.paper
                font.pixelSize: 20
                weight: 700
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Media.pick(source.modelData)
            }
        }
    }
}
