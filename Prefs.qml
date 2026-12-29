pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// How the bar looks and where things sit. Type !settings in the launcher to change it.
// It tells Theme.qml what to do. Theme never asks.
Singleton {
    id: root

    readonly property var usual: ({
            tiles: "smoke",
            icons: "black",
            behind: "none",
            numbers: "numbers",
            middle: "clock",
            bar: "stays",
            speed: "normal",
            clock: "minutes",
            hidden: []
        })

    // smoke, glass, black or white
    property string tiles: usual.tiles
    // What apps look like: black, or colour for the ones in your icon theme
    property string icons: usual.icons
    // none, or strip for one long bar behind the tiles
    property string behind: usual.behind
    // What workspaces show: numbers, dots or kanji
    property string numbers: usual.numbers
    // clock or workspaces
    property string middle: usual.middle
    // stays, or tucks away until you want it
    property string bar: usual.bar
    // calm, normal or quick
    property string speed: usual.speed
    // minutes or seconds
    property string clock: usual.clock
    // Tiles you don't want: weather, vitals, media, bluetooth, battery
    property var hidden: usual.hidden

    readonly property bool strip: behind === "strip"
    readonly property bool tucks: bar === "tucks"
    readonly property bool seconds: clock === "seconds"
    readonly property bool dots: numbers === "dots"
    readonly property real pace: ({ calm: 1.6, quick: 0.6 })[speed] ?? 1
    onTilesChanged: Theme.tiles = tiles
    onPaceChanged: Theme.speed = pace

    // What the settings list shows, in order
    readonly property var rows: [
        { key: "tiles", name: "Tiles", options: [["smoke", "Smoke"], ["glass", "Glass"], ["black", "Black"], ["white", "White"]] },
        { key: "icons", name: "App icons", options: [["black", "Black"], ["colour", "Colour"]] },
        { key: "behind", name: "Behind them", options: [["none", "Nothing"], ["strip", "One strip"]] },
        { key: "numbers", name: "Workspaces", options: [["numbers", "1 2 3"], ["dots", "Dots"], ["kanji", "一二三"]] },
        { key: "middle", name: "In the middle", options: [["clock", "Clock"], ["workspaces", "Workspaces"]] },
        { key: "bar", name: "The bar", options: [["stays", "Stays put"], ["tucks", "Tucks away"]] },
        { key: "speed", name: "Animations", options: [["calm", "Calm"], ["normal", "Normal"], ["quick", "Quick"]] },
        { key: "clock", name: "Clock shows", options: [["minutes", "Minutes"], ["seconds", "Seconds"]] },
        { key: "hidden", name: "Show", options: [["weather", "", "cloud"], ["vitals", "", "chip"], ["media", "", "music"], ["bluetooth", "", "bluetooth"], ["battery", "", "battery"]] },
        { key: "", name: "Or just", options: [["surprise", "Surprise me"], ["reset", "Back to normal"]] }
    ]

    function shows(tile: string): bool {
        return !hidden.includes(tile);
    }
    // Whether an option is the one in use
    function on(key: string, option: string): bool {
        return key === "hidden" ? shows(option) : key !== "" && root[key] === option;
    }
    function choose(key: string, option: string): void {
        if (key === "hidden")
            put({ hidden: shows(option) ? [...hidden, option] : hidden.filter(tile => tile !== option) });
        else if (option === "surprise")
            surprise();
        else if (option === "reset")
            put(usual);
        else
            put({ [key]: option });
    }

    // Shuffles the look, but leaves alone what's shown and how it behaves
    function surprise(): void {
        const before = JSON.stringify(all());
        for (let tries = 0; tries < 20 && JSON.stringify(all()) === before; tries++) {
            const next = {};
            for (const key of ["tiles", "behind", "numbers", "middle"]) {
                const options = rows.find(row => row.key === key).options;
                next[key] = options[Math.floor(Math.random() * options.length)][0];
            }
            put(next);
        }
    }

    function all(): var {
        return { tiles, icons, behind, numbers, middle, bar, speed, clock, hidden };
    }
    function put(some: var): void {
        // Tiles slide to their new places, but only when it's you moving them
        moving = true;
        moved.restart();
        fill(some);
        store.setText(JSON.stringify(all()));
    }
    // Anything it doesn't recognise is left as it was
    function fill(some: var): void {
        for (const row of rows) {
            if (row.key === "" || some[row.key] === undefined)
                continue;
            if (row.key === "hidden") {
                if (Array.isArray(some.hidden))
                    hidden = some.hidden.filter(tile => row.options.some(one => one[0] === tile));
            } else if (row.options.some(one => one[0] === some[row.key])) {
                root[row.key] = some[row.key];
            }
        }
    }

    property bool moving: false
    Timer {
        id: moved
        interval: 700 * root.pace
        onTriggered: root.moving = false
    }

    // Read before anything's drawn, so the bar starts out right
    FileView {
        id: store
        path: Quickshell.statePath("settings.json")
        blockLoading: true
        printErrors: false
    }
    Component.onCompleted: {
        try {
            fill(JSON.parse(store.text()));
        } catch (e) {}
    }
}
