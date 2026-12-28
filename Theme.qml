pragma Singleton

import Quickshell
import Quickshell.Services.UPower
import QtQuick

// Every colour, size and timing lives here.
Singleton {
    id: root

    // Grid: 40px tiles, 8px gaps
    readonly property int tile: 40
    readonly property int gap: 8
    readonly property int stroke: 3

    readonly property color ink: "#120C20"
    readonly property color paper: "#FFFFFF"
    readonly property color yellow: "#FFD23F"
    readonly property color pink: "#FF6B97"
    readonly property color blue: "#58B4FF"
    readonly property color violet: "#B08CFF"
    readonly property color green: "#4FE0A0"
    readonly property color orange: "#FF8F4A"
    readonly property color red: "#FF5A5A"

    // How see-through the dark parts are
    readonly property color smoke: Qt.alpha(ink, 0.8)
    readonly property color idle: Qt.alpha(paper, 0.34)
    readonly property real tint: 0.45

    // Pick one: chivo, barlow, archivo, schibsted, saira, chakra
    // Or try one without editing: UNFOLD_FONT=barlow qs -p ~/Github/unfold
    readonly property string fontChoice: Quickshell.env("UNFOLD_FONT") || "barlow"
    readonly property var fonts: ({
            chivo: ["ChivoMono.ttf"],
            barlow: ["Barlow-SemiBold.ttf", "Barlow-Bold.ttf"],
            archivo: ["Archivo.ttf"],
            schibsted: ["SchibstedGrotesk.ttf"],
            saira: ["Saira.ttf"],
            chakra: ["ChakraPetch-SemiBold.ttf", "ChakraPetch-Bold.ttf"]
        })
    readonly property var fontFiles: fonts[fontChoice] ?? fonts.barlow
    readonly property bool variableFont: fontFiles.length === 1
    readonly property bool fontReady: regular.status === FontLoader.Ready && (variableFont || bold.status === FontLoader.Ready)
    readonly property string font: fontReady ? regular.name : "sans-serif"

    // UNFOLD_SLOW=1 plays everything at a fifth of the speed
    readonly property real pace: Quickshell.env("UNFOLD_SLOW") ? 5 : 1

    // Take over notifications from your other shell
    readonly property bool notifications: Quickshell.env("UNFOLD_NOTIFY") === "1"

    // Tiles that change by themselves: weather, performance and music.
    // They keep still in power saver mode, to go easy on the battery.
    readonly property bool ticker: true
    readonly property bool lively: ticker && PowerProfiles.profile !== PowerProfile.PowerSaver

    // Look lyrics up on lrclib.net. It's sent the name of what you're playing.
    readonly property bool lyrics: true

    // Where the weather is for, like "Dublin". Empty guesses from your internet address.
    readonly property string place: ""

    // Use this lock screen for the Lock and Sleep buttons, in place of your other shell's.
    // Practise first: see the README.
    readonly property bool lock: false

    // Your name on the lock screen. Empty uses your login name.
    readonly property string me: "Craig"

    // The folder of pictures to pick a wallpaper from, for the desktop and the lock screen
    readonly property string wallpapers: Quickshell.shellPath("Wallpaper")

    // The same name always gets the same colour
    function colorFor(name: string): color {
        const colors = [pink, orange, yellow, green, blue, violet];
        let at = 0;
        for (const c of name)
            at = (at * 31 + c.charCodeAt(0)) % 9973;
        return colors[at % colors.length];
    }

    // Hover
    readonly property int openDelay: 70
    readonly property int closeDelay: 260

    // Motion, in ms
    readonly property int stretchTime: 260 * pace
    readonly property int swingTime: 380 * pace
    readonly property int fillTime: 420 * pace
    readonly property int openStep: 42 * pace
    readonly property int closeTime: 115 * pace
    readonly property int closeStep: 5 * pace

    readonly property list<real> outCurve: [0.2, 0.9, 0.3, 1, 1, 1]
    readonly property list<real> swingCurve: [0.2, 1.25, 0.35, 1, 1, 1]
    readonly property list<real> inCurve: [0.5, 0, 0.9, 0.5, 1, 1]

    FontLoader {
        id: regular
        source: Qt.resolvedUrl("fonts/" + root.fontFiles[0])
    }
    // Some fonts keep bold in a second file
    FontLoader {
        id: bold
        source: root.fontFiles.length > 1 ? Qt.resolvedUrl("fonts/" + root.fontFiles[1]) : ""
    }
}
