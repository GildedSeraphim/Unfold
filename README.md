# unfold

A square, colourful bar for Hyprland, built on Quickshell. Everything unfolds from the tile it belongs to.

So far: launcher, workspaces, weather, clock, performance, media, volume, Wi-Fi, Bluetooth, notifications, battery, power, and the prompt for your password.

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
- Start with `!` to see everything unfold can do: clipboard, wallpaper, lock, sleep, restart, shut down, mute. `!w` and Enter is enough for the wallpaper. Typing the name without the `!` finds them too
- The ones you can't take back need Enter twice
- Start with `>` to run a shell command, like `> firefox`
- App icons are from [Papirus](https://github.com/PapirusDevelopmentTeam/papirus-icon-theme) if it's installed. Change `IconTheme` at the top of `shell.qml` to use another set
- Your most opened apps get the biggest tiles. Scroll or keep pressing down for the rest

To open it by tapping Super, add this to your Hyprland config. Take out any other launcher on that key first.

In a Lua config:

    hl.bind("SUPER + SUPER_L", hl.dsp.exec_cmd("qs -p ~/Github/unfold ipc call launcher toggle"), { release = true })

In an older one:

    bindr = SUPER, SUPER_L, exec, qs -p ~/Github/unfold ipc call launcher toggle

## Settings

Type `!settings` in the launcher (`!se` is enough), or give it a key:

    qs -p ~/Github/unfold ipc call launcher settings

- Everything changes as you pick it. Enter keeps it, Escape puts it all back
- Tiles can be smoke, glass, black or white. White changes the menus too, but not the lock screen or the password prompt
- Workspaces can be numbers, dots or kanji. Kanji need a font that has them, like `noto-fonts-cjk`
- Tucks away folds the bar into the top of the screen and gives windows the space. Touch the top edge to get it back. It also looks in when you change workspace
- Surprise me shuffles the look. It leaves alone what's shown and how the bar behaves
- To blur what's behind glass tiles, copy the `unfold-glass` rule below into a Lua Hyprland config, after reading `~/.local/state/unfold/borders.lua` into `saved`

      hl.layer_rule({
          name = "unfold-glass",
          match = { namespace = "^unfold-(bar|levels)$" },
          blur = saved.glass == true,
          ignore_alpha = 0.1,
      })

## Clipboard

Needs `cliphist` and `wl-clipboard`. Type `!c` in the launcher and press Enter, or give it a key:

    qs -p ~/Github/unfold ipc call launcher clipboard

- Type to search. Enter copies it again, Delete forgets it, Escape goes back
- It remembers the last 300 things, including pictures, until you use "Empty clipboard"
- Passwords are left out if your password manager marks them, like KeePassXC does. Anything else you copy is saved, unencrypted, in `~/.cache/cliphist`

## Screenshots and recording

Needs `grim`, `wl-clipboard` and `gpu-screen-recorder`. Type `!s` or `!r` in the launcher, or give them keys:

    qs -p ~/Github/unfold ipc call capture picture
    qs -p ~/Github/unfold ipc call capture video

- Drag a box, or click a window. Space takes the whole screen, Enter takes what's lit up, Tab swaps between a picture and a video, Escape cancels
- Pictures are copied, and saved in `~/Pictures/Screenshots`. Videos go in `~/Videos/Recordings`
- Choose whether a video has the laptop's sound, your microphone, both or neither. It remembers
- Click the red tile in the bar to stop recording, or press the same key again. Restarting unfold doesn't stop it
- To stop Hyprland animating the frozen screen, give the layer `unfold-capture` the `no_anim` rule

## Weather

- The tile says what's about to change, or the temperature if nothing is
- Hover a day to turn everything above it into that day
- Click the tile: check again now
- The forecast is from [open-meteo.com](https://open-meteo.com)
- It finds you by asking [ipinfo.io](https://ipinfo.io) where your internet address is. That can be a town or two out, and a VPN will fool it. Set `place` in `Theme.qml` to use a town instead

## Performance

- The tile is a live graph of how busy the processor is
- Inside: the last while of processor load, graphics, memory, every thread, and network speed
- The map shows what's running. Bigger means it's using more. Switch between memory and processor above it
- Hover an app for a cross. Click it twice to ask that app to close. Anything the desktop needs can't be closed
- It hides on narrow screens when there's music, to leave room

## Tiles that change by themselves

- Weather is mostly what's coming next, with a quick look at something else now and then
- Performance does the same with temperature and memory
- Music goes round the title, the words being sung, and the bars. The bars fill in when nobody's singing
- They hold still in power saver mode. Set `ticker` to `false` in `Theme.qml` to stop them for good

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
- They come from [lrclib.net](https://lrclib.net), which is sent the name, artist, album and length of whatever's playing. Set `lyrics` to `false` in `Theme.qml` to turn that off

## Volume

- The tile fills up as it gets louder
- Hover: open
- Click the tile: mute
- Scroll on the tile or any level: 5% steps
- Drag a level: set it
- Click an app's letter, or middle click any level: mute
- Click an output: switch to it

## Window borders

unfold can colour the border of the window you're using to match its workspace. It writes its colours to `~/.local/state/unfold/borders.lua` whenever they change, then asks Hyprland to reload. In a Lua config, this is all you need:

    local colours = dofile(os.getenv("HOME") .. "/.local/state/unfold/borders.lua")
    for i = 1, 10 do
        hl.window_rule({
            name = "unfold-workspace-" .. i,
            match = { workspace = tostring(i) },
            border_color = "rgb(" .. colours[(i - 1) % #colours + 1] .. ")",
        })
    end

Square corners, a 3px border and 8px gaps match the bar.

## kitty

unfold also writes the colours for kitty's cursor, selection and links to `~/.local/state/unfold/kitty.conf`, and tells any open kitty to read them. Add this to the end of `kitty.conf`:

    include ${HOME}/.local/state/unfold/kitty.conf

Or use the whole look, with tabs like the workspaces. It needs JetBrains Mono. This replaces your `kitty.conf`, so keep a copy of yours first:

    cp -r ~/Github/unfold/extras/kitty/* ~/.config/kitty/

It opens fish, so take out `shell fish` if you use something else.

## fastfetch

The squares from the launcher, and labels in the same colours:

    mkdir -p ~/.config/fastfetch
    ln -sf ~/Github/unfold/extras/fastfetch/config.jsonc ~/.config/fastfetch/

## fish prompt

Blocks for your folder, the branch (green when clean, yellow with how many files changed), anything that took over three seconds, and the code when something fails:

    mkdir -p ~/.config/fish/functions
    cp ~/Github/unfold/extras/fish/fish_prompt.fish ~/.config/fish/functions/

Delete that file to go back to the one you had.

## Discord

With [Vencord](https://vencord.dev) or Vesktop, unfold puts a matching theme in its themes folder and keeps the colours up to date. Turn it on in Discord's settings, under Vencord, Themes.

- It's built on [system24](https://github.com/refact0r/system24) and [midnight](https://github.com/refact0r/midnight-discord), which Discord downloads when it starts
- To change something, edit `extras/discord/unfold.theme.css` and restart unfold. The copy in the themes folder gets written over

## Volume and brightness keys

- Blocks fold out from the right of the screen when either one changes, whatever changed it, and go away by themselves
- While they're out, drag up and down them or scroll
- They don't show while the volume section is open, since it says the same thing
- Brightness needs `brightnessctl`. The keys themselves are set in your Hyprland config

## Wallpaper

- Put pictures in the `Wallpaper` folder. Git ignores it, so they stay on your computer
- The desktop and the lock screen always show the same one
- To use a different folder, set `wallpapers` in `Theme.qml`
- Videos work too: mp4, webm, mkv, mov and gif. They need `ffmpeg`, `qt6-multimedia` and `qt6-multimedia-ffmpeg`, and never make a sound
- A video plays all the time when you're plugged in. On battery, it only plays while there are no windows on the workspace. It holds still behind anything fullscreen, on the lock screen, and in power saver mode

To change it, type `!w` in the launcher and press Enter. Then:

- Left and right change it as you go. Scrolling, or clicking a picture, works too
- Up and down change the colours: yours, or six from the wallpaper. Distinct ones are easier to tell apart, close ones are truer to the picture
- Enter keeps it. Escape puts back what you had
- Wallpaper colours never include red, because that's for warnings

Or from a terminal:

    qs -p ~/Github/unfold ipc call wallpaper next
    qs -p ~/Github/unfold ipc call wallpaper previous

## Workspaces

- One small square per open window
- Click: go there. Scroll: next or previous
- Hover: a map of its windows. Click one to jump to it
- Red means something there wants attention

## Clock

While something's running, the tile shows the time and a wall of little blocks. The wall comes apart from its open end as time runs out. With more than one thing running, the one that ends first leads and the others get a small square each.

- Middle click the tile: pause or carry on
- Click it when a timer's done: put it away
- Everything keeps going if you restart unfold, and still ends on time

What's inside:

- **Calendar**: click the date. Scroll or use the arrows to change month, and click a day to count down to it. Holidays have a pink dot
- **Timer**: scroll the digits, or pick a length. `!timer 10` in the launcher starts one straight away. So do `!timer 90s` and `!timer 1h30`
- **Focus**: four rounds with breaks between. Scroll a length to change it. Quiet stops notifications while you focus, and only turns off what it turned on. The seven days at the bottom open your history. Add your own words in `Lines.qml`
- **Stopwatch**: scroll the laps for older ones
- **World**: up to five cities. Hover one for its next sunrise or sunset, and click its sun or moon to remove it
- **Coming up**: your countdowns, and public holidays

Holidays are from [Nager.Date](https://date.nager.at). It's only sent your country, worked out from your time zone, and the year. Messages when time's up need `libnotify`, and the sound needs `sound-theme-freedesktop`.

You can give any of it a key:

    qs -p ~/Github/unfold ipc call clock open timer
    qs -p ~/Github/unfold ipc call clock timer 10
    qs -p ~/Github/unfold ipc call clock focus
    qs -p ~/Github/unfold ipc call clock pause

`open` takes calendar, timer, focus, stopwatch, world or soon. Opened that way it stays until you press Escape, click somewhere else or use the same key again. Space pauses. `focus` starts a session, or pauses it.

## Wi-Fi

- The icon shows how strong the signal is. All faint means it's on but not connected
- Click the tile: on or off. Click a row: connect or disconnect
- New network: click it, type the password, Enter. Hold the eye to see what you've typed. Escape backs out
- If the password's wrong it tells you and asks again, even for a network you've joined before
- Hover a saved network for a cross. Click it twice to forget the network
- Networks that need a username, like eduroam, still have to be set up elsewhere

## Bluetooth

- Click the tile: on or off. Click a row: connect or disconnect
- A square under the icon for each device that's connected
- "Add a device" looks for anything nearby. Put yours in pairing mode, then pick it
- Hover a device for a cross. Click it twice to forget the device
- Devices that make you type or confirm a code may refuse to pair

## Battery

- The icon drains with the battery, and climbs over and over while it's charging
- Green means plugged in, red means 15% or less
- Click a mode to switch power profile (needs power-profiles-daemon)

## Notifications

Only one shell can receive these at a time. If another one is running, unfold waits for it to quit. To leave them to the other shell, set `notifications` to `false` in `Theme.qml`, or run:

    UNFOLD_NOTIFY=0 qs -p ~/Github/unfold

- Click a card to open it, right click to dismiss it
- Each shows the app's icon, and the picture it came with if there is one
- Scroll the list to see older ones. The strip under the bell shows how far down you are
- Click the bell for quiet mode. Urgent ones still come through
- Apps running in the background sit in a row at the top. Click one to open it, right click for its menu

## Power

- Click to lock or sleep
- Hold for a second to restart or shut down
- Sleep locks first

## Lock screen

Try it in an ordinary window first. This can't lock you out:

    qs -p ~/Github/unfold/preview.qml

Then practise the real thing. With the bar running, this really locks, then opens by itself after 30 seconds:

    qs -p ~/Github/unfold ipc call lock practice

The Lock and Sleep buttons use the real one, without the 30 seconds. Set `lock` to `false` in `Theme.qml` if another shell should do it.

To lock when you're away or the laptop sleeps, install [hypridle](https://github.com/hyprwm/hypridle), start it with Hyprland, and put this in `~/.config/hypr/hypridle.conf`:

    general {
        lock_cmd = qs -p ~/Github/unfold ipc call lock lock
        before_sleep_cmd = loginctl lock-session
        inhibit_sleep = 3
    }
    listener {
        timeout = 300
        on-timeout = loginctl lock-session
    }

`inhibit_sleep = 3` makes sleep wait until the screen has really locked.

- Type your password, or touch the fingerprint reader. The green tile means the reader is listening
- Fingerprints need `fprintd`, with a finger added by `fprintd-enroll`
- Wrong tries are never counted, so typos can't block your account
- Escape clears what you've typed
- Notifications show how many and from which apps, never what they say
- It uses the same wallpaper as the desktop. Set `me` in `Theme.qml` for your name

### If you get stuck

Press Ctrl+Alt+F3, log in, and run this. It works even if the lock screen has crashed, and your apps stay open:

    ~/Github/unfold/rescue

It starts unfold again with the practice lock, and tells you which keys take you back. Then type your password, or wait 30 seconds.

It needs this in your Hyprland config, or Hyprland won't let a new lock screen take over from a crashed one. In a Lua config:

    hl.config({ misc = { allow_session_lock_restore = true } })

To rehearse, save your work, lock the screen, then run `~/Github/unfold/rescue crash` from Ctrl+Alt+F3 before the real thing.

If all else fails, `loginctl terminate-user $USER` always gets you out, but closes everything you had open.

## Password prompt

- Pops up when an app needs your password to change something on the system. Try it with `pkexec true`, which does nothing
- Starts with your account. If others can approve it too, click the name to switch
- Enter sends it, Escape cancels
- Needs Quickshell built with Polkit support, and no other password prompt running (like `polkit-gnome` or `hyprpolkitagent`)

## Files

- `Theme.qml`: colours, sizes and timings
- `Prefs.qml`: what you've chosen in the settings
- `Hues.qml`: picks colours from the wallpaper
- `Borders.qml`: tells Hyprland the colours for window borders, kitty the ones for its cursor, and fills in the Discord theme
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
- `Capture.qml`, `CaptureView.qml`, `CaptureWindow.qml`, `RecordTile.qml`: takes screenshots and recordings, what you choose with, the window it's in, and the red tile
- `TrayTile.qml`: one app in the background, above the notifications
- `Clips.qml`, `ClipTile.qml`: what you've copied, and one row of it in the launcher
- `Launch.qml`, `LauncherTile.qml`, `AppTile.qml`, `PictureTile.qml`: what the launcher finds, the launcher, one tile in it, and one picture in its wallpaper switcher
- `Wallpapers.qml`, `Wallpaper.qml`, `Film.qml`, `Backdrop.qml`: which wallpaper is up, drawing it, playing it if it's a video, and the window it's in
- `Levels.qml`, `Brightness.qml`, `Strip.qml`, `StripWindow.qml`: volume and brightness, the blocks that show them, and the window they're in
- `Icon.qml`, `LiveIcon.qml`: the icons, and the ones that change with a level
- `Weather.qml`, `WeatherTile.qml`, `DayTile.qml`, `Sky.qml`: the forecast, its section, one day, and the pixel sky
- `Lock.qml`, `Locker.qml`: does the locking, and asks for it. `LockScreen.qml`, `Slab.qml`: what it looks like, and one block of it
- `Permission.qml`, `PermissionCard.qml`: asks for your password for other apps, and what that looks like
- `Password.qml`, `Finger.qml`: check your password and fingerprint, with the rules in `pam/`. `preview.qml`: the window to try it in
- `Vitals.qml`, `VitalsTile.qml`, `AppMap.qml`, `Tank.qml`: performance readings, their section, the map of apps, and a meter
- `Flip.qml`: text that folds over when it changes
- `Roller.qml`: scrolling
- `Chrono.qml`, `Lines.qml`, `History.qml`: the timer, focus sessions and stopwatch, what focus says to you, and how much you've done
- `Dates.qml`, `Places.qml`: countdowns and holidays, and the time in other cities
- `Crumble.qml`: the clock's tile while something's running. `Rolling.qml`: its digits
- `CalendarPage.qml`, `TimerPage.qml`, `FocusPage.qml`, `WatchPage.qml`, `WorldPage.qml`, `SoonPage.qml`: what's inside the clock
- `Flap.qml`, `Sand.qml`: one split board digit, and the hourglass
- `Press.qml`: a block you can press
- `Workspace.qml`, `Clock.qml`, `MediaTile.qml`, `Volume.qml`, `WifiTile.qml`, `BluetoothTile.qml`, `BellTile.qml`, `BatteryTile.qml`, `PowerTile.qml`: the sections, made from the parts above
- `Reach.qml`: the part of the screen a section can be clicked in
- `Bar.qml`: the window

All fonts are under the SIL Open Font License. Each licence is in `fonts/`.
