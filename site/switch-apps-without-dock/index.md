Canonical: https://fusebar.clothpath.com/switch-apps-without-dock/

Updated: 2026-12-30

# How to switch apps on a Mac without the Dock

By [Huang Lizhuo](https://github.com/huanglizhuo) · Updated December 30, 2026

**Short answer**: Turn on “Automatically hide and show the Dock” in System Settings > Desktop & Dock. Then press Command-Tab to switch between open apps, and Command-Space to open any app with Spotlight. FuseBar adds a clickable, numbered row of running apps in the menu bar panel.

## Hide the Dock

1. Open the Apple menu > System Settings > Desktop & Dock.
2. Turn on “Automatically hide and show the Dock”.

The Dock returns when you move the pointer to its edge of the screen, and you can turn the option off at any time. FuseBar never changes Dock settings; its “Dock auto-hide settings” link only opens this pane.

## Use what macOS already has

- **Command-Tab** switches to the next most recently used of your open apps.
- **Command-`** (the key above Tab on many keyboards) switches between windows of the current app.
- **Command-Space** opens Spotlight; type an app's name and press Return.

For many people these are enough, with nothing to install.

## See running apps in FuseBar

1. Click the FuseBar ring in the menu bar. Up to 12 running apps sit above the search box, most recently used first; the app you came from takes the last visible slot.
2. Click an icon, or press Command-1 to Command-9. Hold Command to see the numbers. The panel stays open so you can keep switching; Escape closes it.
3. Right-click an icon to hide or show the app, quit it, reveal it in Finder, or force quit after a confirmation.
4. Record a quick-open shortcut under Settings > General to open the panel, with search focused, from any app.

## Coding layout

If you hide the Dock to give your editor more room, turn on “Coding layout: apps and projects first” in FuseBar's settings. Status shrinks to a row of icons, and a project area below offers buttons for the folder, preview URL and repository of the project you select.

![FuseBar coding layout with running apps, status icons and project shortcuts (sample data)](https://fusebar.clothpath.com/assets/img/coding.webp)

Coding layout, shown with sample data.

## What FuseBar does not replace

FuseBar switches apps, not individual windows, and does not show Dock badges or pinned Dock folders. ⌘1–⌘9 work while its panel is open. It does not hide other apps' menu bar icons, and it needs macOS 14 or later.

## Options side by side

| Way | Best for | Install |
| --- | --- | --- |
| Command-Tab | Jumping to an app you used recently | Built in |
| Spotlight | Opening any app by name | Built in |
| FuseBar | Seeing running apps and clicking or numbering them | Free app |

## Common questions

### How do I see which apps are open with the Dock hidden?

Hold Command and press Tab to see the app switcher. FuseBar's panel also lists running apps.

### Does FuseBar hide the Dock for me?

No. You turn on auto-hide in System Settings yourself. FuseBar never changes Dock settings.

### How do I get the Dock back?

Turn off “Automatically hide and show the Dock” under System Settings > Desktop & Dock.

### What is FuseBar's shortcut for switching apps?

Command-1 to Command-9 pick from the running-app row while the panel is open. The shortcut that opens the panel has no default; you record your own.

## Sources

macOS steps and shortcuts were checked against Apple's pages on 2026-12-30.

- [Apple: Change Desktop & Dock settings on Mac](https://support.apple.com/guide/mac-help/mchlp1119/mac)
- [Apple: Mac keyboard shortcuts](https://support.apple.com/102650)
- [Apple: Open apps on Mac](https://support.apple.com/guide/mac-help/mchlp1014/mac)

[Download FuseBar for macOS](https://github.com/huanglizhuo/FuseBar/releases/download/v1.6.3/FuseBar-1.6.3-macOS.zip)

## Related pages

- [Keep a Mac awake](https://fusebar.clothpath.com/keep-mac-awake/)
- [Switch audio output](https://fusebar.clothpath.com/switch-audio-output-mac/)
- [Open apps by typing](https://fusebar.clothpath.com/open-mac-apps-by-typing/)
- [FuseBar vs Bartender](https://fusebar.clothpath.com/fusebar-vs-bartender/)
- [FuseBar home page](https://fusebar.clothpath.com/)
