Canonical: https://fusebar.clothpath.com/

Updated: 2027-01-01

# FuseBar, a free Mac menu bar app

More room for code.

FuseBar is a free, native macOS menu bar app that puts system status, app switching, sound, Bluetooth, input sources and Keep Awake into one menu bar ring.

Hide the Dock and duplicate system icons, and reach everything from that ring.

[Download for macOS](https://github.com/huanglizhuo/FuseBar/releases/download/v1.7.0/FuseBar-1.7.0-macOS.zip) [Source on GitHub ↗](https://github.com/huanglizhuo/FuseBar)

Free · macOS 14 or later · Apple silicon & Intel · Notarized by Apple

Version 1.7.0 · released December 31, 2026 · [Changelog](https://fusebar.clothpath.com/changelog/)

![FuseBar home panel with running apps, search, status rows, and volume control (sample data)](https://fusebar.clothpath.com/assets/img/home-panel.webp)

The home panel, rendered by the app with sample data.

## FuseBar in 24 seconds

[Download the intro video (MP4)](https://fusebar.clothpath.com/assets/fusebar-intro.mp4)

An animation with music and captions, no voiceover: the menu bar shows a red 15%, the Energy panel lists the apps using the most power, a forgotten node process is found and ended after a confirmation, four status icons merge into one ring, typing connects AirPods and opens Xcode, Keep Awake keeps the screen on, the Dock hides, ⌘1–⌘3 switch apps, and the ring becomes the app icon. The panels were rendered from FuseBar 1.7.0 with sample data; it is not a recording of a real Mac.

## Switch Wi-Fi, Bluetooth and sound output from side menus

Sound, Wi-Fi, Bluetooth, Battery, Input Source, and Keep Awake open beside the panel. Sound outputs order by recent use — including disconnected Bluetooth headphones — and hold their positions while the menu is open.

- Output — Connect a paired Bluetooth headset and switch output in one step.
- Wi-Fi — Join personal networks; network-name permission is optional.
- Keep Awake — Like caffeinate: indefinitely, 1 or 5 hours, or until a set time, and it stops if the Mac runs hot. Closing the lid still sleeps the Mac.

[How to switch audio output on a Mac](https://fusebar.clothpath.com/switch-audio-output-mac/) [How to keep a Mac awake](https://fusebar.clothpath.com/keep-mac-awake/)

![FuseBar main panel beside the Wi-Fi side menu (sample data)](https://fusebar.clothpath.com/assets/img/side-wifi.webp)

A side menu opens beside its parent row, flipping to the other side near a screen edge.

## Open apps and connect devices by typing

Type a name and press Return. One search box opens installed apps by name, initials, or pinyin — and switches sound outputs, connects Bluetooth devices, changes input sources, and opens System Settings panes.

- Quick open — Record a global shortcut that opens FuseBar with the search box focused.
- ↵ — Runs the result; its category and action sit beside its name.
- → ← — Open a status side menu, or step back out of it.
- ⌘1–9 — Switch the first nine running apps while the menu stays open.

[How to open Mac apps by typing](https://fusebar.clothpath.com/open-mac-apps-by-typing/)

![Searching in FuseBar lists sound outputs and a Bluetooth device, each labelled with its action (sample data)](https://fusebar.clothpath.com/assets/img/search.webp)

Sound and Bluetooth results state what Return will do before you press it.

## Hide the Dock, keep apps and projects close

Coding layout trades status rows for compact icons and your current project's shortcuts: open its folder, preview URL, or repository in the apps you already use.

- Apps — Up to twelve running apps, most recent first; right-click to quit.
- Projects — Open in Finder, VS Code, Cursor, Zed, Xcode, or Terminal.
- Low battery — Below 20% on battery, the icon becomes red percentage digits with an exclamation mark; switchable in Settings.

[How to switch apps without the Dock](https://fusebar.clothpath.com/switch-apps-without-dock/)

![FuseBar coding layout with running apps, compact status icons, and project shortcuts (sample data)](https://fusebar.clothpath.com/assets/img/coding.webp)

Coding layout keeps status to one row and puts the current project next to it.

## FuseBar features, privacy and limits

What it does and what it leaves alone, taken from how the app behaves today.

**Free and native**

Built with Swift and AppKit. Universal binary, signed with Developer ID, and notarized by Apple.

No account, ads, subscription, or analytics. Never checks for updates in the background.

**The ring in the menu bar**

Battery arc around it, Wi-Fi or sound in the center, four volume dots and one priority status marker below.

Readings it cannot get stay blank or show as unknown — never guessed.

**Five languages**

The app is available in English, Simplified Chinese, Japanese, French and Spanish.

It follows your Mac's preferred languages.

**Input sources**

Pick any enabled input source by its native icon. After a switch, the ring can flash it or keep it visible.

Mode switches inside a third-party input method may not change the system input source.

**Energy**

See the whole Mac's power draw and the eight apps using the most CPU energy, with suggestions and a button to quit them.

Measured only while the panel is open. App figures leave out the display and GPU.

**Local data and permissions**

Preferences and recent-use lists stay in local settings on your Mac. Copied diagnostics withhold device, network, and project names.

Bluetooth permission is optional. Location is asked for Wi-Fi names only, never coordinates.

**Menu bar and Dock**

You hide duplicate system icons in System Settings and turn on Dock auto-hide yourself, inside the app’s linked settings panes.

FuseBar never moves, injects, or hides other menu bar items, and never changes Dock settings.

**Network and hardware limits**

Wi-Fi status reports the connection, not whether the internet is reachable.

Some Bluetooth LE accessories and devices with hardware-only volume controls have limits.

## FuseBar price, requirements and download

| Fact | FuseBar |
| --- | --- |
| Price | $0, with no in-app purchase |
| Current version | 1.7.0, released December 31, 2026 |
| Download | [FuseBar 1.7.0 ZIP](https://github.com/huanglizhuo/FuseBar/releases/download/v1.7.0/FuseBar-1.7.0-macOS.zip) (3.4 MB) |
| System | macOS 14 or later |
| Processors | Apple silicon and Intel |
| Interface languages | English, Simplified Chinese, Japanese, French and Spanish |
| Permissions | Bluetooth and Location, both optional |
| Distribution | GitHub Releases, signed with Developer ID and notarized by Apple |

Facts last checked 2026-12-27

## FuseBar, Bartender or Caffeine?

They are different kinds of tool. FuseBar does not replace a menu bar manager.

| Question | FuseBar | Menu bar managers, such as Bartender | Keep-awake tools, such as Caffeine |
| --- | --- | --- | --- |
| Main job | Status, app switching and device controls in one panel | Managing which menu bar items are shown | Stopping the Mac from sleeping, dimming the screen or starting the screen saver |
| Hides other apps' icons | No | Yes | Not a listed feature |
| Keeps the Mac awake | Yes, with Keep Awake; closing the lid still sleeps the Mac | Not a listed feature | Yes, with an optional timeout |
| Price | Free | Bartender is paid, with a free trial | Caffeine is open source (MIT license); its site lists no price |
| Pick it if | You want status and everyday controls in one place | You want to hide or rearrange other apps' icons | You only want a menu bar switch that stops sleep |

Sources: Bartender details are from our [FuseBar vs Bartender comparison](https://fusebar.clothpath.com/fusebar-vs-bartender/), which links its official site; Caffeine details are from [caffeine-app.net](https://www.caffeine-app.net/). Checked 2026-12-27

## Questions about FuseBar

### How do I stop my Mac from going to sleep?

Run a keep-awake session, which holds the screen on and the Mac awake until you stop it or the time runs out. In FuseBar, open Keep Awake and choose indefinitely, 1 or 5 hours, or a set time; closing the lid still sleeps the Mac. [Ways to keep a Mac awake](https://fusebar.clothpath.com/keep-mac-awake/)

### How can I switch the sound output on a Mac quickly?

Pick the output from a menu bar control, or type its name into a search box. FuseBar lists recently used outputs first, including disconnected Bluetooth headphones, and connects and switches in one step. [How to switch audio output on a Mac](https://fusebar.clothpath.com/switch-audio-output-mac/)

### How do I open apps on a Mac without the Dock?

Turn on Dock auto-hide and open apps by typing their names. FuseBar's search box finds installed apps by name, initials or pinyin, and its panel lists up to 12 running apps. [How to switch apps without the Dock](https://fusebar.clothpath.com/switch-apps-without-dock/)

### How do I hide duplicate system icons in the Mac menu bar?

Turn them off yourself in System Settings → Menu Bar, or Control Center on older macOS. FuseBar shows that status in its ring and panel but never changes the setting for you. [If you want to manage other apps' icons](https://fusebar.clothpath.com/fusebar-vs-bartender/)

### Is FuseBar free?

Yes. FuseBar is free, with no account, ads, subscription or in-app purchase. You download it from GitHub Releases.

### Does FuseBar hide other menu bar icons?

No. FuseBar never hides, moves or changes other apps' icons. You can hide duplicate system icons yourself in System Settings.

### How is FuseBar different from Bartender?

Bartender manages the menu bar icons you already have. FuseBar brings system status and everyday controls into its own panel and leaves other icons alone. [See the comparison](https://fusebar.clothpath.com/fusebar-vs-bartender/).

### Can FuseBar replace Caffeine?

For keeping the screen on and the Mac awake, yes: run Keep Awake indefinitely, for 1 or 5 hours, or until a set time. It stops if the Mac runs hot.

### Why does FuseBar ask for location permission?

Only because macOS requires it to show Wi-Fi network names and scan for networks. It is optional, and FuseBar never asks for your coordinates.

### Does the Mac stay awake with the lid closed?

No. Closing the lid still sleeps the Mac, even while Keep Awake is running.

### Which Macs and macOS versions are supported?

macOS 14 or later, on both Apple silicon and Intel Macs.

### Does FuseBar collect data?

No. The FuseBar app has no analytics or developer servers; preferences and recent-use lists stay on your Mac. [Read the privacy policy](https://fusebar.clothpath.com/privacy/).

### Is FuseBar open source?

No. The source code is public on [GitHub](https://github.com/huanglizhuo/FuseBar) for anyone to read, but the repository has no license file, so it does not grant the rights an open-source license would, such as reusing or redistributing the code.

### Is FuseBar on the Mac App Store?

No. FuseBar is not available on the Mac App Store. Download it from [GitHub Releases](https://github.com/huanglizhuo/FuseBar/releases), where builds are signed with Developer ID and notarized by Apple.

### Does FuseBar work on macOS 26 Tahoe?

Yes. FuseBar is developed and tested on macOS 26 Tahoe. The oldest version it supports is macOS 14.

### How is FuseBar different from Raycast or Control Center?

They overlap in places, but FuseBar is built around a menu bar ring that shows battery, network and volume at a glance and opens a panel of status and controls. Its search box opens apps and switches devices. [Raycast](https://www.raycast.com/) is a launcher that can be extended with extensions. [Control Center](https://support.apple.com/guide/mac-help/mchl50f94f8f/mac) is built into macOS and gives quick access to settings such as AirDrop, Wi-Fi and Focus.

### How do I uninstall FuseBar?

Turn off Launch at login in FuseBar's Settings, quit with the power button in the panel, and move FuseBar from Applications to the Trash. To delete its saved settings too, choose Go → Go to Folder in Finder, open `~/Library/Preferences`, and trash `com.clothpath.fusebar.plist`. If you used a version before 1.7.0, also trash the FuseBar folder (`com.clothpath.fusebar`) in `~/Library/Containers`. Files and project folders you added are not touched. If you hid system icons or turned on Dock auto-hide, change those back in System Settings.

## Install FuseBar on your Mac

Download, move, open. Universal build, signed and notarized. Source code and release history are public on GitHub.

1. Download — Get the latest ZIP from GitHub Releases, extract it, and move FuseBar to Applications. Quit an older version before replacing it.
2. Click the ring — Open FuseBar and click its ring in the menu bar. It lives without a Dock icon, and the first-run guide shows what each part does.
3. Reclaim the bar — In System Settings → Menu Bar, hide duplicate system icons yourself, and turn on Dock auto-hide if you want the full height back.

[Download latest release](https://github.com/huanglizhuo/FuseBar/releases/download/v1.7.0/FuseBar-1.7.0-macOS.zip) [Release notes & checksums ↗](https://github.com/huanglizhuo/FuseBar/releases)
