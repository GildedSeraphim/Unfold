# unfold

A square, colourful bar for Hyprland, built on Quickshell. Everything unfolds from the tile it belongs to.

So far: launcher, workspaces, weather, clock, media, volume, Wi-Fi, Bluetooth, notifications, battery and power.

## Try it

    git clone https://github.com/ItsXyzzy/Unfold
    qs -p /unfold

It runs beside whatever shell you already have. Ctrl+C stops it. Saving any file reloads it.

    UNFOLD_SLOW=1 qs -p ~/Github/unfold

plays every animation at a fifth of the speed.

    UNFOLD_FONT=saira qs -p ~/Github/unfold

tries another font: barlow, chivo, archivo, schibsted, saira or chakra. Set the one you like in `Theme.qml`.

## Launcher

- Hover it, or open it from the keyboard (below). Start typing to search
- Arrow keys move, Enter opens, Escape clears and then closes
- Sums work: `12*4`, `15% * 80`, `(3+4)^2`. Enter copies the answer
- Commands work: lock, sleep, restart, shut down, mute. Restart and shut down need Enter twice
- Start with `>` to run a shell command, like `> firefox`
- Your most opened apps get the biggest tiles. Scroll or keep pressing down for the rest

To open it by tapping Super, add this to your Hyprland config. Take out any other launcher on that key first.

In a Lua config:

    hl.bind("SUPER + SUPER_L", hl.dsp.exec_cmd("qs -p ~/Github/unfold ipc call launcher toggle"), { release = true })

In an older one:

    bindr = SUPER, SUPER_L, exec, qs -p ~/Github/unfold ipc call launcher toggle

## Weather

- The tile says what's about to change, or the temperature if nothing is
- Hover a day to turn everything above it into that day
- Click the tile: check again now
- The forecast is from [open-meteo.com](https://open-meteo.com)
- It finds you by asking [ipinfo.io](https://ipinfo.io) where your internet address is. That can be a town or two out, and a VPN will fool it. Set `place` in `Theme.qml` to use a town instead

## Media

- Only there when something can play
- Click the tile: play or pause. Click the cover: open the app
- Drag the time to move through the track
- The bars are your sound, bass on the left and treble on the right. They need [cava](https://github.com/karlstav/cava) installed. Change how they move in `cava.conf`
- With more than one app playing, each gets a letter. Click one to switch

### Equalizer

Runs the equalizer in [Easy Effects](https://github.com/wwmm/easyeffects), version 8.2.8 or newer. The preset needs an Equalizer in it.

- Drag across the bars to draw a curve. Right click a bar: back to 0
- The buttons, left to right: on or off, previous preset, next preset, flat
- Changes are live but never saved over your presets. Load a preset again to undo them

### Lyrics

- They follow the song. Click a line to jump to it
- They come from [lrclib.net](https://lrclib.net), which is sent the name, artist, album and length of what's playing. Set `lyrics` to `false` in `Theme.qml` to turn that off

## Volume

- Hover: open
- Click the tile: mute
- Scroll on the tile or any level: 5% steps
- Drag a level: set it
- Click an app's letter, or middle click any level: mute
- Click an output: switch to it

## Workspaces

- One small square per open window
- Click: go there. Scroll: next or previous
- Hover: a map of its windows. Click one to jump to it
- Red means something there wants attention

## Clock

- Hover: open the calendar
- Scroll on the tile or the calendar, or use the arrows: change month
- Click the tile, or Today: back to this month

## Wi-Fi and Bluetooth

- Click the tile: on or off
- Click a row: connect or disconnect
- New Wi-Fi network: click it, type the password, Enter. Escape backs out
- New Bluetooth devices still need pairing elsewhere

## Battery

- Green means plugged in, red means 15% or less
- Click a mode to switch power profile (needs power-profiles-daemon)

## Notifications

Only one shell can receive these at a time, so they stay with your other shell until you say otherwise. To try them here, stop the other shell and run:

    UNFOLD_NOTIFY=1 qs -p ~/Github/unfold

To keep them, set `notifications` to `true` in `Theme.qml`.

- Click a card to open it, right click to dismiss it
- Click the bell for quiet mode. Urgent ones still come through

## Power

- Click to lock or sleep
- Hold for a second to restart or shut down
- Locking needs a lock screen that listens for `loginctl lock-session`

## Files

- `Theme.qml`: colours, sizes and timings
- `Section.qml`: a tile plus the things that unfold from it
- `Block.qml`: one square, hinged on one edge
- `Level.qml`: a draggable meter
- `HoverGate.qml`: decides which section is open
- `Audio.qml`: PipeWire
- `MeterFace.qml`, `SwitchFace.qml`: what a closed tile looks like
- `Stem.qml`, `Entry.qml`: lists
- `NoticeCard.qml`: one notification. `Cover.qml`: album art
- `Desktop.qml`, `Wifi.qml`, `Notices.qml`, `Media.qml`: Hyprland, Wi-Fi, notifications and players
- `Effects.qml`, `Lyrics.qml`: Easy Effects and lrclib.net. `Curve.qml`, `Verses.qml`: the blocks that show them
- `Launch.qml`, `LauncherTile.qml`, `AppTile.qml`: what the launcher finds, the launcher, and one tile in it
- `Weather.qml`, `WeatherTile.qml`, `DayTile.qml`, `Sky.qml`: the forecast, its section, one day, and the pixel sky
- `Roller.qml`: scrolling
- `Workspace.qml`, `Clock.qml`, `MediaTile.qml`, `Volume.qml`, `WifiTile.qml`, `BluetoothTile.qml`, `BellTile.qml`, `BatteryTile.qml`, `PowerTile.qml`: the sections, made from the parts above
- `Reach.qml`: the part of the screen a section can be clicked in
- `Bar.qml`: the window

All fonts are under the SIL Open Font License. Each licence is in `fonts/`.
