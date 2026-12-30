Canonical: https://fusebar.clothpath.com/open-mac-apps-by-typing/

Updated: 2026-12-30

# How to open Mac apps by typing

By [Huang Lizhuo](https://github.com/huanglizhuo) · Updated December 30, 2026

**Short answer**: Press Command-Space to open Spotlight, type the app's name and press Return. If you use FuseBar, a free menu bar app, record a quick-open shortcut, then type a name, initials such as “vsc”, or pinyin such as “wx” for 微信, and press Return.

## Open an app with Spotlight

1. Press Command-Space.
2. Type the app's name.
3. Press Return to open the result. Use the arrow keys to pick another one.

Spotlight is built into macOS and also finds files, emails and messages. If you use several input sources and Command-Space switches them instead, change the conflicting shortcut in System Settings.

## Open an app with FuseBar

1. Record a quick-open shortcut in the first-run guide or under Settings > General.
2. Press it. The panel opens with the search box focused. Clicking the menu bar ring works too.
3. Type, move with ↑ and ↓, and press Return. These keys keep working while a pinyin input method is composing. Escape closes the panel.

![FuseBar search results listing sound outputs and a Bluetooth device with the action of each (sample data)](https://fusebar.clothpath.com/assets/img/search.webp)

The same box also finds devices; shown with sample data.

Running apps and installed apps appear in the same result list, so one habit covers both: switching to an app that is already open, and launching one that is not. When two matches rank equally, apps you used recently come first among the running ones. You can also click a result instead of pressing Return, and the other rows in the list, such as devices, say what they will do before you choose them.

## How names are matched

- Any part of a name. Exact and beginning-of-name matches rank first.
- Initials of names with several separate words: “vsc” finds Visual Studio Code.
- Full pinyin or pinyin initials for Chinese names: “weixin” or “wx” for 微信.
- The file name on disk, so a localised app can still be found by its English name, for example Terminal.

## What the search covers

| Searching for | FuseBar search |
| --- | --- |
| Apps | Running apps, plus apps in /Applications, /System/Applications, your own Applications folder and their first-level subfolders |
| Devices | Sound outputs, paired Bluetooth devices, input sources |
| Settings and actions | A set of System Settings panes, Keep Awake and FuseBar's own actions |
| Files and projects | Only the files, folders and projects you added to FuseBar |
| File contents, the web, calculations | No; use Spotlight for files |

There is no typo tolerance or letter-skipping match, and the app list is refreshed only when needed, while you search. FuseBar is free and needs macOS 14 or later.

## Common questions

### How do I open an app on a Mac using only the keyboard?

Press Command-Space, type the name and press Return. With FuseBar, use your quick-open shortcut instead of Command-Space.

### Can I find Chinese-named apps by pinyin in FuseBar?

Yes. Both full pinyin and initials work, so `weixin` or `wx` finds 微信.

### Does FuseBar search inside files?

No. It matches the names of files and folders you added to it, not their contents, and does not index your disk. Use Spotlight for that.

### Why does an app not show up in FuseBar search?

It is probably not running and installed outside the Applications folders that FuseBar reads, or nested deeper than one subfolder.

## Sources

Spotlight steps were checked against Apple's pages on 2026-12-30.

- [Apple: Find what you need with Spotlight on Mac](https://support.apple.com/guide/mac-help/mchlp1008/mac)
- [Apple: Mac keyboard shortcuts](https://support.apple.com/102650)

[Download FuseBar for macOS](https://github.com/huanglizhuo/FuseBar/releases/download/v1.6.3/FuseBar-1.6.3-macOS.zip)

## Related pages

- [Keep a Mac awake](https://fusebar.clothpath.com/keep-mac-awake/)
- [Switch audio output](https://fusebar.clothpath.com/switch-audio-output-mac/)
- [Apps without the Dock](https://fusebar.clothpath.com/switch-apps-without-dock/)
- [FuseBar vs Bartender](https://fusebar.clothpath.com/fusebar-vs-bartender/)
- [FuseBar home page](https://fusebar.clothpath.com/)
