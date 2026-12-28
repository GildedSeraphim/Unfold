pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Gives Hyprland the colours for window borders, so they match the workspaces in the bar.
// It writes them down and asks Hyprland to look again. config/unfold.lua over there does the rest,
// which means the borders are right from login, and switching workspace never waits for this.
Singleton {
    id: root

    // Something has to mention this file for it to start
    function wake(): void {}

    // In the order Workspace.qml uses them. The final colours, not the ones on the way.
    readonly property string wanted: {
        const c = Theme.picked;
        const list = [c.pink, c.orange, c.yellow, c.green, c.blue].map(hex => `"${hex.replace("#", "").toUpperCase()}"`);
        return `-- Written by unfold. Changes here won't last.\nreturn { ${list.join(", ")} }\n`;
    }
    property string written: ""

    FileView {
        id: store
        path: `${Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state"}/unfold/borders.lua`
        blockLoading: true
        printErrors: false
        onSaved: telling.running = true
    }
    Component.onCompleted: {
        written = store.text();
        settling.restart();
    }

    // Waits until you've stopped flicking through colours
    onWantedChanged: settling.restart()
    Timer {
        id: settling
        interval: 700
        onTriggered: {
            if (root.wanted === root.written)
                return;
            root.written = root.wanted;
            store.setText(root.wanted);
        }
    }
    Process {
        id: telling
        command: ["hyprctl", "reload", "config-only"]
    }
}
