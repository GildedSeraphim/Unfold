import Quickshell
import Quickshell.Wayland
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
    implicitHeight: Theme.tile + Theme.gap + 640
    exclusiveZone: Theme.tile + Theme.gap
    color: "transparent"

    // Only takes the keyboard while a Wi-Fi password is being typed
    WlrLayershell.keyboardFocus: wifi.typing ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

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
        Reach { section: media }
        Reach { section: volume }
        Reach { section: wifi }
        Reach { section: bluetooth }
        Reach { section: bell }
        Reach { section: battery }
        Reach { section: power }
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

    // Hides on screens too narrow to fit it beside the clock
    MediaTile {
        id: media
        gate: hover
        visible: Media.player !== null && x > clock.x + clock.width
        x: root.width - 608
        y: Theme.gap
    }

    Volume {
        id: volume
        gate: hover
        x: root.width - 416
        y: Theme.gap
    }

    WifiTile {
        id: wifi
        gate: hover
        x: root.width - 304
        y: Theme.gap
    }

    BluetoothTile {
        id: bluetooth
        gate: hover
        x: root.width - 256
        y: Theme.gap
    }

    BellTile {
        id: bell
        gate: hover
        x: root.width - 208
        y: Theme.gap
    }

    BatteryTile {
        id: battery
        gate: hover
        x: root.width - 160
        y: Theme.gap
    }

    PowerTile {
        id: power
        gate: hover
        x: root.width - 48
        y: Theme.gap
    }
}
