import Quickshell
import Quickshell.Hyprland
import QtQuick

Item {
    id: root

    required property HoverGate gate
    required property var screen

    // Each screen shows its own workspace as the active one
    readonly property int active: Hyprland.monitorFor(screen)?.activeWorkspace?.id ?? Hyprland.focusedWorkspace?.id ?? 0
    property int last: 0

    // Which one is unfolded, so the bar knows where clicks should land
    property Section unfolded: null

    // Dots are closer together, apart from the long one
    readonly property int pitch: (Prefs.dots ? 14 : Theme.tile) + Theme.gap
    readonly property int long: Prefs.dots && active >= 1 && active <= Desktop.count ? 24 : 0
    width: Desktop.count * pitch - Theme.gap + long
    height: Theme.tile
    z: unfolded ? 2 : 1

    onActiveChanged: {
        const forwards = active > last;
        for (let i = 0; i < list.count; i++)
            list.itemAt(i)?.turn(i + 1 === active, forwards);
        last = active;
    }

    Roller {
        id: roller
        onStepped: by => {
            const next = Math.max(1, Math.min(Desktop.count, root.active - by));
            if (next !== root.active)
                Desktop.show(next);
        }
    }

    Repeater {
        id: list
        model: Desktop.count

        Workspace {
            id: tile
            required property int index

            gate: root.gate
            key: "workspace" + number
            number: index + 1
            x: index * root.pitch + (number > root.active ? root.long : 0)
            Behavior on x {
                enabled: Prefs.dots || Prefs.moving
                NumberAnimation {
                    duration: 300 * Theme.pace
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.swingCurve
                }
            }

            onScrolled: steps => roller.roll(steps)
            onOpenChanged: {
                if (open)
                    root.unfolded = tile;
                else if (root.unfolded === tile)
                    root.unfolded = null;
            }
            Component.onCompleted: {
                settle(number === root.active);
                root.last = root.active;
            }
        }
    }
}
