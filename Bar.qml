import Quickshell
import QtQuick

PanelWindow {
    id: root

    anchors {
        top: true
        left: true
        right: true
    }

    // The window is taller than the bar so there's room to unfold into.
    // Only the bar's height is reserved, and the mask lets clicks through the rest.
    implicitHeight: Theme.tile + Theme.gap + 440
    exclusiveZone: Theme.tile + Theme.gap
    color: "transparent"

    mask: Region {
        Region {
            x: workspaces.x
            y: workspaces.y
            width: workspaces.width
            height: workspaces.height
        }
        Region {
            readonly property Section open: workspaces.unfolded
            x: workspaces.x + (open?.x ?? 0)
            y: workspaces.y + Theme.tile
            width: open?.spanWidth ?? 0
            height: open ? open.spanHeight - Theme.tile : 0
        }
        Reach { section: clock }
        Reach { section: volume }
    }

    HoverGate {
        id: hover
    }

    Workspaces {
        id: workspaces
        gate: hover
        screen: root.screen
        x: Theme.gap
        y: Theme.gap
    }

    Clock {
        id: clock
        gate: hover
        x: Math.round((root.width - width) / 2)
        y: Theme.gap
    }

    Volume {
        id: volume
        gate: hover
        x: root.width - 416
        y: Theme.gap
    }
}
