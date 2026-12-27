pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick
import Qt.labs.folderlistmodel

// Easy Effects, over the same socket its own command line uses.
// Changes are live. Saved presets are never written to, so loading one again undoes them.
Singleton {
    id: root

    // Only connected while the media section is open
    property bool listening: false
    onListeningChanged: {
        starting = 0;
        state = "waiting";
        socket.connected = listening;
        if (listening)
            patience.restart();
    }

    // waiting, away (not running), missing (no equalizer in the preset), old (too old to control), ready
    property string state: "waiting"
    readonly property bool connected: socket.connected
    readonly property bool ready: state === "ready"

    property string preset: ""
    property int instance: 0
    property bool bypassed: false
    property bool allBypassed: false
    readonly property bool on: ready && !bypassed && !allBypassed

    // Sorted from low to high. `index` is the band's number in Easy Effects.
    property var bands: []
    property var gains: []
    // How many dB the top of the curve stands for
    property real range: 12

    readonly property var presets: {
        const names = [];
        for (let i = 0; i < files.count; i++)
            names.push(files.get(i, "fileBaseName"));
        return names;
    }
    FolderListModel {
        id: files
        folder: `file://${Quickshell.env("XDG_DATA_HOME") || Quickshell.env("HOME") + "/.local/share"}/easyeffects/output`
        nameFilters: ["*.json"]
        showDirs: false
        caseSensitive: false
    }

    // Replies come back in the order they were asked for, one per line
    property var waiting: []

    function ask(questions: var): void {
        waiting = [...waiting, ...questions.map(q => q[1])];
        socket.write(questions.map(q => q[0] + "\n").join(""));
        socket.flush();
    }
    function tell(message: string): void {
        socket.write(message + "\n");
        socket.flush();
    }
    function path(property: string): string {
        return `output:equalizer:${instance}:${property}`;
    }

    function read(): void {
        const found = [];
        ask([
            // The bypass reply has no line ending, so it arrives stuck to the front of the next one
            ["get_global_bypass\nget_last_loaded_preset:output", reply => {
                allBypassed = reply.charAt(0) === "1";
                preset = reply.slice(1);
            }],
            ...[0, 1, 2, 3].map(id => [`get_property:output:equalizer:${id}:numBands`, reply => {
                if (!reply.startsWith("error"))
                    found.push([id, parseInt(reply)]);
                if (id < 3)
                    return;
                if (found.length === 0)
                    state = "missing";
                else
                    readBands(found[0][0], found[0][1]);
            }])
        ]);
    }

    function readBands(id: int, count: int): void {
        instance = id;
        const heard = [];
        const questions = [[`get_property:${path("bypass")}`, reply => bypassed = reply === "true"]];
        for (let i = 0; i < count; i++) {
            questions.push([`get_property:${path(`left:band${i}Frequency`)}`, reply => heard.push({ index: i, hz: parseFloat(reply), gain: 0 })]);
            questions.push([`get_property:${path(`left:band${i}Gain`)}`, reply => {
                heard[i].gain = parseFloat(reply);
                if (i === count - 1)
                    settle(heard);
            }]);
        }
        ask(questions);
    }

    function settle(heard: var): void {
        // Single bands can only be reached from version 8.2.8
        if (heard.some(b => isNaN(b.hz) || isNaN(b.gain))) {
            state = "old";
            return;
        }
        heard.sort((a, b) => a.hz - b.hz);
        range = Math.max(12, ...heard.map(b => Math.ceil(Math.abs(b.gain))));
        bands = heard;
        gains = heard.map(b => b.gain);
        state = "ready";
    }

    function setGain(at: int, db: real): void {
        const value = Math.max(-range, Math.min(range, Math.round(db * 2) / 2));
        if (!ready || gains[at] === value)
            return;
        const next = [...gains];
        next[at] = value;
        gains = next;
        // Both sides, for presets that split left and right
        tell(`set_property:${path(`left:band${bands[at].index}Gain`)}:${value}\nset_property:${path(`right:band${bands[at].index}Gain`)}:${value}`);
    }
    function flatten(): void {
        for (let i = 0; i < bands.length; i++)
            setGain(i, 0);
    }

    function toggle(): void {
        if (!ready)
            return;
        const off = on;
        if (!off && allBypassed) {
            allBypassed = false;
            tell("global_bypass:0");
        }
        bypassed = off;
        tell(`set_property:${path("bypass")}:${off}`);
    }

    function load(name: string): void {
        preset = name;
        tell(`load_preset:output:${name}`);
        reread.restart();
    }
    function step(by: int): void {
        if (presets.length === 0)
            return;
        const at = presets.indexOf(preset);
        load(presets[at < 0 ? 0 : (at + by + presets.length) % presets.length]);
    }

    // Starts it when it isn't running, or opens its window when it is
    function open(): void {
        if (connected) {
            tell("show_window");
        } else {
            starting = 12;
            state = "waiting";
            Quickshell.execDetached(["easyeffects", "--service-mode"]);
            retry.restart();
        }
    }

    property int starting: 0
    Timer {
        id: retry
        interval: 700
        repeat: true
        onTriggered: {
            if (root.connected || !root.listening || root.starting-- <= 0) {
                stop();
                if (!root.connected)
                    root.state = "away";
                return;
            }
            socket.connected = true;
        }
    }
    // Gives a new preset a moment to land
    Timer {
        id: reread
        interval: 250
        onTriggered: if (root.connected) root.read()
    }
    // Versions too old to answer would leave it waiting forever
    Timer {
        id: patience
        interval: 2500
        onTriggered: if (root.connected && root.state === "waiting") root.state = "old"
    }

    Socket {
        id: socket
        path: `${Quickshell.env("XDG_RUNTIME_DIR")}/EasyEffectsServer`
        onConnectedChanged: {
            root.waiting = [];
            if (connected) {
                patience.restart();
                root.read();
            } else if (root.listening) {
                root.state = "away";
            }
        }
        onError: if (!connected && root.starting <= 0) root.state = "away"
        parser: SplitParser {
            onRead: line => {
                const next = root.waiting[0];
                root.waiting = root.waiting.slice(1);
                if (next)
                    next(line);
            }
        }
    }
}
