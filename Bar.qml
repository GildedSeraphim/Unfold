import Quickshell
import Quickshell.Hyprland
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

    // Only takes the keyboard for the launcher, or while a Wi-Fi password is being typed
    WlrLayershell.keyboardFocus: menu.open || wifi.typing ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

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
        Reach { section: menu }
        Reach { section: weather }
        Reach { section: vitals }
        Region {
            x: recorder.x
            y: recorder.y
            width: recorder.shown ? recorder.width : 0
            height: recorder.height
        }
    }

    HoverGate {
        id: hover
    }

    // Clicking anywhere else puts the launcher away.
    // Hyprland ends any grab when a panel takes the keyboard, so this has to start
    // after the launcher has the keyboard, or it shuts as soon as it opens.
    readonly property bool pinnedMenu: menu.open && hover.pinned
    property bool watching: false
    onPinnedMenuChanged: if (!pinnedMenu) watching = false
    Timer {
        interval: 200
        running: root.pinnedMenu && !root.watching
        onTriggered: root.watching = true
    }
    HyprlandFocusGrab {
        active: root.watching
        windows: [root]
        onCleared: if (menu.open) menu.close()
    }
    Connections {
        target: Launch
        function onToggled(): void {
            const screen = Hyprland.focusedMonitor?.name ?? "";
            if (screen === "" || screen === root.screen?.name)
                menu.toggle();
        }
    }

    LauncherTile {
        id: menu
        gate: hover
        x: Theme.gap
        y: Theme.gap
    }

    Workspaces {
        id: workspaces
        gate: hover
        screen: root.screen
        x: 56
        y: Theme.gap
    }

    // Hides on screens too narrow to fit it beside the workspaces
    WeatherTile {
        id: weather
        gate: hover
        visible: x > workspaces.x + workspaces.width
        x: clock.x - width - Theme.gap
        y: Theme.gap
    }

    Clock {
        id: clock
        gate: hover
        x: Math.round((root.width - width) / 2)
        y: Theme.gap
    }

    // Balances the weather, on the other side of the clock. It gives way to music when there isn't room for both.
    VitalsTile {
        id: vitals
        gate: hover
        visible: x + width + Theme.gap <= (media.visible ? media.x : volume.x)
        x: clock.x + clock.width + Theme.gap
        y: Theme.gap
    }

    // Hides on screens too narrow to fit it beside the clock
    MediaTile {
        id: media
        gate: hover
        visible: Media.player !== null && x > clock.x + clock.width
        // Makes room for the recording tile
        property real aside: recorder.shown ? recorder.width + Theme.gap : 0
        Behavior on aside {
            NumberAnimation { duration: 260 * Theme.pace; easing.type: Easing.OutCubic }
        }
        x: root.width - 544 - aside
        y: Theme.gap
    }

    RecordTile {
        id: recorder
        x: volume.x - width - Theme.gap
        y: Theme.gap
    }

    Volume {
        id: volume
        gate: hover
        x: root.width - 352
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
