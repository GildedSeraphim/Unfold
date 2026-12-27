pragma Singleton

import Quickshell
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import QtQuick

Singleton {
    id: root

    // playerctld only repeats what the real players say
    readonly property var players: Mpris.players.values.filter(p => !p.dbusName.includes("playerctld"))

    // Whatever's playing wins, then the one you picked, then the last one that played
    property string picked: ""
    property string recent: ""
    readonly property var player: {
        const playing = players.filter(p => p.isPlaying);
        const pool = playing.length > 0 ? playing : players;
        return pool.find(p => p.dbusName === picked) ?? pool.find(p => p.dbusName === recent) ?? pool[0] ?? null;
    }
    readonly property bool playing: player?.isPlaying ?? false
    // Remembered a moment later, so choosing a player never depends on itself
    onPlayingChanged: Qt.callLater(remember)
    onPlayerChanged: Qt.callLater(remember)

    function remember(): void {
        if (player?.isPlaying && recent !== player.dbusName)
            recent = player.dbusName;
    }

    readonly property string title: player?.trackTitle || player?.identity || ""
    readonly property string artist: player?.trackArtist || player?.trackAlbum || ""
    readonly property string art: player?.trackArtUrl ?? ""
    readonly property real length: player?.lengthSupported ? player.length : 0
    readonly property real position: player?.positionSupported ? player.position : 0
    readonly property real progress: length > 0 ? Math.max(0, Math.min(1, position / length)) : 0

    function pick(which: var): void {
        for (const other of players) {
            if (other !== which && other.isPlaying && other.canPause)
                other.pause();
        }
        picked = which.dbusName;
        if (which.canPlay && !which.isPlaying)
            which.play();
    }

    function seek(to: real): void {
        if (player?.canSeek && length > 0)
            player.position = Math.max(0, Math.min(1, to)) * length;
    }

    function clock(seconds: real): string {
        const s = Math.max(0, Math.floor(seconds));
        const minutes = Math.floor(s / 60) % 60;
        const hours = Math.floor(s / 3600);
        const tail = `${String(s % 60).padStart(2, "0")}`;
        return hours > 0 ? `${hours}:${String(minutes).padStart(2, "0")}:${tail}` : `${minutes}:${tail}`;
    }

    // Players don't announce their position, so it has to be asked for
    Timer {
        running: root.playing
        interval: 1000
        repeat: true
        onTriggered: root.player?.positionChanged()
    }

    // The last second or so of real sound, newest last. Only listens while it's on screen.
    readonly property int bars: 13
    property bool listening: false
    property var history: Array(bars).fill(0)
    property real ceiling: 0.2

    PwNodePeakMonitor {
        id: monitor
        node: Pipewire.defaultAudioSink
        enabled: root.listening && root.playing
    }
    Timer {
        running: root.listening
        interval: 80
        repeat: true
        onTriggered: {
            const peak = root.playing ? monitor.peak : 0;
            // Measured against how loud it's been lately, so quiet songs still move
            root.ceiling = Math.max(0.05, peak, root.ceiling * 0.985);
            root.history = [...root.history.slice(1), Math.pow(peak / root.ceiling, 2.2)];
        }
    }
}
