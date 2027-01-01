# FuseBar

[![OctoCounts](https://api.octocounts.com/badge/huanglizhuo/FuseBar/branch/main)](https://octocounts.com/?q=https%3A%2F%2Fgithub.com%2Fhuanglizhuo%2FFuseBar&ref=main)

**English** · [简体中文](README.zh-Hans.md) · [Website](https://fusebar.clothpath.com/)

<img src="docs/previews/app-icon/default-256.png" alt="FuseBar app icon" width="96" height="96">

**More room for code. Your Mac essentials in one menu bar.**

FuseBar is a free, native macOS menu bar app that puts system status, app switching, sound, Bluetooth, input sources and Keep Awake into one menu bar ring. Hide the Dock to give your editor more room, and use FuseBar to get back to everything else: type to open an app, switch the sound output, connect a Bluetooth device, keep your Mac awake like `caffeinate`, or open a System Settings pane.

Free and native for macOS 14 or later. No account, ads, subscription, or analytics.

<img src="docs/previews/fusebar-intro.webp" alt="24-second FuseBar intro: a red 15% battery warning, the Energy panel lists the apps using the most power, a forgotten node process is found and ended, four status icons fuse into one orb, typing connects AirPods and opens Xcode, Keep Awake keeps the screen on, the Dock hides, and the orb becomes the app icon" width="800">

## Download

Get the latest version from [GitHub Releases](https://github.com/huanglizhuo/FuseBar/releases/latest). The app is universal (Apple silicon and Intel), signed with Developer ID, and notarized by Apple.

Or install it with Homebrew:

```sh
brew tap huanglizhuo/fusebar https://github.com/huanglizhuo/FuseBar
brew trust --cask huanglizhuo/fusebar/fusebar
brew install --cask huanglizhuo/fusebar/fusebar
```

Move FuseBar to Applications and open it. It lives in the menu bar and has no Dock icon: click its ring to open the panel and the first-run guide. FuseBar is available in English, Simplified Chinese, Japanese, French, and Spanish, and follows your Mac's preferred languages.

## Features

- **Status ring.** Battery around the ring with its percentage in an opening at the top, network or sound output in the center, and volume as four dots. Below 20% on battery power, the menu bar icon defaults to a red percentage with an exclamation mark (such as `15%!`); a Settings switch restores the red ring. A marker at the bottom flags critical battery, lost or unusable Wi-Fi, low battery, charging, or mute; Settings can show the volume percentage there instead. Values FuseBar can't read stay blank or show as unknown.
- **Side menus.** Battery shows time remaining and Low Power Mode. Wi-Fi scans and joins personal networks. Bluetooth connects and disconnects paired devices. Sound switches the output and sets the volume, with connection progress for Bluetooth audio. Guide: [switch sound output](https://fusebar.clothpath.com/switch-audio-output-mac/).
- **Search.** Type to open any installed app by name, initials ("vsc"), or pinyin ("wx" for 微信). The same box switches sound outputs, connects Bluetooth devices, changes input sources, and opens projects, saved files, and System Settings panes. Sound and Bluetooth results show their category and what Return will do. The installed-app catalog refreshes on demand. Guide: [open apps by typing](https://fusebar.clothpath.com/open-mac-apps-by-typing/).
- **Running apps.** Up to 12 above search, most recent first. ⌘1–⌘9 open the first nine; hold Command to see their numbers. Right-click to hide, reveal in Finder, quit normally, or confirm a force quit. Guide: [switch apps without the Dock](https://fusebar.clothpath.com/switch-apps-without-dock/).
- **Input sources.** Pick any enabled input source by its native icon. After a switch, the ring shows the new source for two seconds, or always if you prefer.
- **Coding layout.** Compact status icons plus each project's folder, preview, and repository links. Open the folder in the app you choose, such as Finder, Visual Studio Code, Cursor, Zed, Xcode, or Terminal.
- **Keep Awake** (`caffeinate`). Keep the screen on and the Mac awake, like Caffeine, indefinitely, for 1 or 5 hours, or until a set time; it stops if the Mac runs hot. Closing the lid still sleeps the Mac. Guide: [keep a Mac awake](https://fusebar.clothpath.com/keep-mac-awake/).
- **Energy.** Shows the whole Mac's power draw and the eight apps using the most CPU energy; expand one to see its processes. Suggestions point out apps that keep using a lot of energy or keep the Mac awake, with a button to quit them. FuseBar measures only while the panel is open.
- **Keyboard.** Record a quick-open shortcut to open FuseBar with search focused. ↑/↓ and Return pick a result, even while pinyin is composing; → opens a status's side menu and ← closes it; Escape closes the side menu, then the panel.
- **Diagnostics.** Settings can copy a summary without Wi-Fi, device, file, or project names for a bug report. Error text is withheld from the copy and stays visible inside the app. FuseBar never checks for updates in the background.

## Screenshots

<img src="docs/previews/side-wifi-en.png" alt="FuseBar main panel with running apps, search, and status rows, next to the Wi-Fi side submenu" width="682">

<img src="docs/previews/coding-en.png" alt="FuseBar coding layout with running apps, compact status icons, and project links" width="336">
<img src="docs/previews/search-en.png" alt="FuseBar search listing sound outputs and a Bluetooth device, each labeled with the action Return performs" width="336">

<details>
<summary>More: side submenus, dark appearance, input sources, Keep Awake, first-run guide, and Settings</summary>

<img src="docs/previews/side-input-sources-en.png" alt="Composed layout preview of the main panel with an input-source side submenu" width="682">

<img src="docs/previews/status-en.png" alt="FuseBar status layout with running apps, search, status rows, volume control, and a centered shortcut footer" width="336">
<img src="docs/previews/status-dark-en.png" alt="FuseBar status layout in dark appearance" width="336">

<img src="docs/previews/input-sources-en.png" alt="Input-source selection with native icons and the current selection" width="316">
<img src="docs/previews/keep-awake-en.png" alt="Keep Awake side menu with duration presets and the current selection" width="316">
<img src="docs/previews/guide-en.png" alt="First-run guide with the quick-open shortcut recorder and search tips" width="336">

<img src="docs/previews/settings-en.png" alt="Settings window, General tab: center icon, ring preferences, and bottom slot options" width="556">
<img src="docs/previews/projects-en.png" alt="Settings window, Projects tab: project folder, the app that opens it, preview, and repository" width="556">

</details>

The intro and screenshots use sample data with native FuseBar views, not recordings of live hardware. See the [screenshot index](docs/previews/README.md) for all five languages.

## Privacy

Your data stays on your Mac. Bluetooth access is optional. Location permission is requested only if you want Wi-Fi network names and nearby-network scans, and FuseBar never asks for your coordinates. Basic features keep working if you decline. Energy readings stay in memory and are never saved. FuseBar does not run in the App Sandbox, which would hide other apps' energy use and block quitting them. Read the [privacy policy](docs/PRIVACY.md).

## Limitations

- FuseBar never hides, moves, or changes other menu bar icons or your Dock settings. Hide duplicate system icons in System Settings → Menu Bar (Control Center on older macOS), and turn on Dock auto-hide yourself through the **Dock auto-hide settings** link.
- Notification Center, privacy indicators, and the active app's menus stay under macOS control. See the [capability map](docs/SYSTEM_CAPABILITY_RESEARCH.md) (Chinese).
- Wi-Fi status shows the connection, not whether the internet is reachable. Some Bluetooth LE accessories may not be listed, and some external audio devices don't support software volume.
- App energy figures cover the CPU only, not the display or GPU, and leave out processes of the system and other users. Whole-Mac power is unknown on Macs without a battery.
- Switching modes inside a third-party input method may not change the system input source.

Hardware coverage and open checks are tracked in the [validation notes](docs/VALIDATION.md) (mostly Chinese).

## Build

Open `FuseBar.xcodeproj` and choose the **FuseBar** scheme. To build without a developer certificate:

```sh
xcodebuild -project FuseBar.xcodeproj -scheme FuseBar -configuration Debug \
  -derivedDataPath build CODE_SIGN_IDENTITY=- CODE_SIGN_STYLE=Manual build
open build/Build/Products/Debug/FuseBar.app
```

With the configured development team, run `zsh Scripts/build.sh` and `zsh Scripts/test.sh`. `project.yml` is the source of truth: run `xcodegen generate` after adding files or changing build settings. There are no third-party runtime dependencies.

## More

- Website: [FuseBar vs Bartender](https://fusebar.clothpath.com/fusebar-vs-bartender/) · [Changelog](https://fusebar.clothpath.com/changelog/) · [Privacy](https://fusebar.clothpath.com/privacy/)
- [Release workflow](Distribution/README.md) · [Product plan](docs/PLAN.md) (Chinese) · [App icon design](Design/AppIcon/DESIGN.md) (Chinese)
- Report bugs and ideas in [GitHub Issues](https://github.com/huanglizhuo/FuseBar/issues).
- The visual layout was inspired by [CircleStatusBar](https://github.com/artemnovichkov/CircleStatusBar). FuseBar's drawing and system integration are implemented independently.
