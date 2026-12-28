pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Gives Hyprland the colours for window borders, so they match the workspaces in the bar,
// and kitty the ones for its tabs and cursor.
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
    // kitty's tabs read the list above. This is for the rest of it.
    readonly property string kittyWanted: {
        const c = Theme.picked;
        return `# Written by unfold. Changes here won't last.\ncursor ${c.violet}\nselection_background ${c.violet}\nactive_border_color ${c.violet}\nurl_color ${c.blue}\n`;
    }
    property string kittyWritten: ""

    readonly property string folder: `${Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state"}/unfold`

    FileView {
        id: store
        path: root.folder + "/borders.lua"
        blockLoading: true
        printErrors: false
        onSaved: {
            telling.running = true;
            nudging.restart();
        }
    }
    FileView {
        id: kittyStore
        path: root.folder + "/kitty.conf"
        blockLoading: true
        printErrors: false
        onSaved: nudging.restart()
    }
    Component.onCompleted: {
        written = store.text();
        kittyWritten = kittyStore.text();
        settling.restart();
    }

    // Waits until you've stopped flicking through colours
    onWantedChanged: settling.restart()
    onKittyWantedChanged: settling.restart()
    Timer {
        id: settling
        interval: 700
        onTriggered: {
            if (root.wanted !== root.written) {
                root.written = root.wanted;
                store.setText(root.wanted);
            }
            if (root.kittyWanted !== root.kittyWritten) {
                root.kittyWritten = root.kittyWanted;
                kittyStore.setText(root.kittyWanted);
            }
        }
    }
    Process {
        id: telling
        command: ["hyprctl", "reload", "config-only"]
    }
    // Every kitty that's open reads its settings again, once both files are down
    Timer {
        id: nudging
        interval: 150
        onTriggered: tellingKitty.running = true
    }
    Process {
        id: tellingKitty
        command: ["sh", "-c", 'pkill -USR1 -u "$(id -u)" -x kitty']
    }
}
