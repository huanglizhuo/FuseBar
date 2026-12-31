Canonical: https://fusebar.clothpath.com/keep-mac-awake/

Updated: 2026-12-30

# How to keep your Mac from going to sleep

By [Huang Lizhuo](https://github.com/huanglizhuo) · Updated December 30, 2026

**Short answer**: For a permanent change, adjust the timers in System Settings. For a single task, run `caffeinate` in Terminal. For a menu bar switch, use an app such as Caffeine or FuseBar's Keep Awake. With FuseBar, closing the lid still puts the Mac to sleep.

## Change the sleep settings in macOS

These are the steps in Apple's current guide for System Settings. Labels differ between macOS versions, and some options depend on your Mac.

1. Open the Apple menu > System Settings > Lock Screen, and choose longer times for turning the display off on battery and on power adapter when inactive.
2. On a laptop, open Battery, click Options, and turn on “Prevent automatic sleeping on power adapter when the display is off”.
3. On a desktop Mac, open Energy (called Energy Saver on macOS 14) and turn on “Prevent automatic sleeping when the display is off”.

This stays in effect until you change it back, so it suits a Mac that should always behave this way.

## Use caffeinate in Terminal

`caffeinate` ships with macOS and needs no installation. It holds off sleep only while it is running; press Control-C to stop it.

- `caffeinate -d` keeps the display from sleeping.
- `caffeinate -d -t 3600` does the same for 3600 seconds, one hour.
- `caffeinate -i make` prevents idle sleep until the `make` command finishes.
- `caffeinate -s` prevents system sleep, and only works on AC power.

Run `man caffeinate` to read the other options.

## Use Caffeine

Caffeine is a small open-source menu bar app. Click its cup icon to stop the Mac from sleeping, dimming the screen or starting the screen saver; click again to turn it off. Right-click or Command-click for preferences and a timeout. The current version needs macOS 11 or later.

## Use Keep Awake in FuseBar

FuseBar is a free menu bar app for macOS 14 or later. Keep Awake is built into its panel and keeps the screen on, so the Mac stays awake too.

1. Click the FuseBar ring in the menu bar.
2. Open the Keep Awake row. In Coding layout, which has no such row, type “keep awake” in the search box and pick Keep Awake or Keep Awake for 1 Hour.
3. Choose Infinite, 1 hr, 5 hr, or Until… with a time of day. Choose Off to stop.

![FuseBar panel with the Keep Awake side menu and its duration choices (sample data)](https://fusebar.clothpath.com/assets/img/side-keep-awake.webp)

The Keep Awake side menu, shown with sample data.

FuseBar stops the session by itself if the Mac runs hot. A session that was running when you quit FuseBar resumes at the next launch unless its end time has passed. A script can stop the session with `open "fusebar://awake/stop"`; there is deliberately no link that starts a session.

## What happens when you close the lid

FuseBar's Keep Awake does not cover a closed lid: the Mac goes to sleep, even mid-session. If a download or build has to continue, leave the lid open. FuseBar also does not change the sleep settings in System Settings.

## Which option to use

| Option | Good for | How it ends |
| --- | --- | --- |
| System Settings | A permanent habit, nothing to install | You change the setting back |
| `caffeinate` | Terminal users and scripted tasks | Control-C, a timeout, or the command finishing |
| Caffeine | A single-purpose menu bar switch | Click again, or a set duration |
| FuseBar | Keep-awake next to sound, Bluetooth and app switching | Off, a timer, or a hot Mac |

## Common questions

### Can FuseBar keep a MacBook awake with the lid closed?

No. Closing the lid still sleeps the Mac while Keep Awake is running.

### How do I turn the screen off but keep the Mac running?

Let the display turn off, and turn on the “Prevent automatic sleeping” option under Battery > Options or Energy. In Terminal, `caffeinate -i` prevents idle sleep without keeping the display on.

### Is there a built-in Mac command to prevent sleep?

Yes, `caffeinate`. It is part of macOS, and `man caffeinate` lists its options.

### Can FuseBar replace Caffeine?

For keeping the screen on and the Mac awake, yes, with timed or unlimited sessions. If a sleep switch is all you want, Caffeine is the smaller tool.

## Sources

Checked on 2026-12-30. `caffeinate` options are from its manual page in macOS.

- [Apple: Set sleep and wake settings for your Mac](https://support.apple.com/guide/mac-help/mchle41a6ccd/mac)
- [Apple: the same guide for macOS 14](https://support.apple.com/guide/mac-help/mchle41a6ccd/14.0/mac/14.0)
- [caffeine-app.net](https://www.caffeine-app.net/)

[Download FuseBar for macOS](https://github.com/huanglizhuo/FuseBar/releases/download/v1.7.0/FuseBar-1.7.0-macOS.zip)

## Related pages

- [Switch audio output](https://fusebar.clothpath.com/switch-audio-output-mac/)
- [Apps without the Dock](https://fusebar.clothpath.com/switch-apps-without-dock/)
- [Open apps by typing](https://fusebar.clothpath.com/open-mac-apps-by-typing/)
- [FuseBar vs Bartender](https://fusebar.clothpath.com/fusebar-vs-bartender/)
- [FuseBar home page](https://fusebar.clothpath.com/)
