# unfold

A square, colourful bar for Hyprland, built on Quickshell. Everything unfolds from the tile it belongs to.

So far: workspaces, clock, volume, Wi-Fi, Bluetooth and battery.

## Try it

    qs -p ~/Github/unfold

It runs beside whatever shell you already have. Ctrl+C stops it. Saving any file reloads it.

    UNFOLD_SLOW=1 qs -p ~/Github/unfold

plays every animation at a fifth of the speed.

    UNFOLD_FONT=saira qs -p ~/Github/unfold

tries another font: barlow, chivo, archivo, schibsted, saira or chakra. Set the one you like in `Theme.qml`.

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

## Files

- `Theme.qml`: colours, sizes and timings
- `Section.qml`: a tile plus the things that unfold from it
- `Block.qml`: one square, hinged on one edge
- `Level.qml`: a draggable meter
- `HoverGate.qml`: decides which section is open
- `Audio.qml`: PipeWire
- `MeterFace.qml`, `SwitchFace.qml`: what a closed tile looks like
- `Stem.qml`, `Entry.qml`: lists
- `Desktop.qml`, `Wifi.qml`: Hyprland and Wi-Fi
- `Roller.qml`: scrolling
- `Workspace.qml`, `Clock.qml`, `Volume.qml`, `WifiTile.qml`, `BluetoothTile.qml`, `BatteryTile.qml`: the sections, made from the parts above
- `Reach.qml`: the part of the screen a section can be clicked in
- `Bar.qml`: the window

All fonts are under the SIL Open Font License. Each licence is in `fonts/`.
