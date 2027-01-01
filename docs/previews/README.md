# FuseBar UI previews

README and device-menu previews refreshed from current source (1.6.1) on December 25, 2026. They are native SwiftUI/AppKit renders using sample system status, a fixed sample running-app list, and this Mac's installed input-source names/icons. They are not live menu-bar captures or hardware-control evidence.

## Reproduce

```sh
zsh Scripts/render-readme-previews.sh docs/previews
zsh Scripts/render-store-screenshots.sh docs/store-screenshots
```

Both scripts accept an absolute or relative output directory and compile a separate temporary `.app` bundle containing the production localizations and asset catalog (so custom symbols such as `logo.bluetooth` render). They never change system language, input source, Dock settings, or saved app preferences: preferences use an isolated `UserDefaults` suite and language uses process-local `-AppleLanguages`.

So that AppKit sliders, switches, and prominent buttons render in their active (accent-colored) state, each temporary `.accessory` app is launched with LaunchServices (`open -n -W`) and briefly hosts key preview windows inside the screen while capturing `cacheDisplay`. Mouse events are ignored and the window placement avoids the mouse so real hover states do not paint into screenshots. The preview process exits on completion and focus returns. Do not add `LSUIElement` to the preview bundle's `Info.plist` (it makes LaunchServices pre-mark the app as a UI-element agent and draw AppKit controls gray/inactive); `.accessory` is set in code after launch.

`SettingsView` General is a scrollable grouped form in a 540×700pt content area. Its preview uses a 556×726pt outer card, showing the full “Ring / Orb & Menu Bar” section and the start of the shortcut section; remaining General settings scroll inside the real window. `docs/store-screenshots` contains three current marketing previews (`01-status.png`, `02-search.png`, `03-preferences.png`, 2880×1800) rendered with English UI and sample data. App Store release is paused, so these are repository previews, not a new App Store submission.

The preview script also writes localized search, dark ring/coding and dark or localized side compositions. Those are sources for the website images in `site/assets/img` and are not all committed here.

## Five-language previews

| Page | English | 简体中文 | 日本語 | Français | Español |
| --- | --- | --- | --- | --- | --- |
| Status layout | [en](status-en.png) | [zh-Hans](status-zh-Hans.png) | [ja](status-ja.png) | [fr](status-fr.png) | [es](status-es.png) |
| Coding layout | [en](coding-en.png) | [zh-Hans](coding-zh-Hans.png) | [ja](coding-ja.png) | [fr](coding-fr.png) | [es](coding-es.png) |
| Input sources | [en](input-sources-en.png) | [zh-Hans](input-sources-zh-Hans.png) | [ja](input-sources-ja.png) | [fr](input-sources-fr.png) | [es](input-sources-es.png) |
| Battery side menu | [en](battery-en.png) | [zh-Hans](battery-zh-Hans.png) | [ja](battery-ja.png) | [fr](battery-fr.png) | [es](battery-es.png) |
| Wi-Fi side menu | [en](wifi-en.png) | [zh-Hans](wifi-zh-Hans.png) | [ja](wifi-ja.png) | [fr](wifi-fr.png) | [es](wifi-es.png) |
| Bluetooth side menu | [en](bluetooth-en.png) | [zh-Hans](bluetooth-zh-Hans.png) | [ja](bluetooth-ja.png) | [fr](bluetooth-fr.png) | [es](bluetooth-es.png) |
| Sound side menu | [en](sound-en.png) | [zh-Hans](sound-zh-Hans.png) | [ja](sound-ja.png) | [fr](sound-fr.png) | [es](sound-es.png) |
| Keep Awake side menu | [en](keep-awake-en.png) | [zh-Hans](keep-awake-zh-Hans.png) | [ja](keep-awake-ja.png) | [fr](keep-awake-fr.png) | [es](keep-awake-es.png) |
| Settings · General | [en](settings-en.png) | [zh-Hans](settings-zh-Hans.png) | [ja](settings-ja.png) | [fr](settings-fr.png) | [es](settings-es.png) |
| Settings · Projects | [en](projects-en.png) | [zh-Hans](projects-zh-Hans.png) | [ja](projects-ja.png) | [fr](projects-fr.png) | [es](projects-es.png) |
| Guide | [en](guide-en.png) | [zh-Hans](guide-zh-Hans.png) | [ja](guide-ja.png) | [fr](guide-fr.png) | [es](guide-es.png) |

Input-source artwork: [light](input-source-icons.png) · [dark](input-source-icons-dark.png). These enlarged comparison diagrams show the same source artwork in the ring and standalone controls.

Status items open separate side submenus; Settings and the project editor open in their own window; the files page keeps in-panel navigation (not captured with `FileShortcutsView`'s standard defaults to avoid showing personal file names). Side compositions pair the main panel with a side menu in one layout frame; they are not evidence of live NSPopover placement:

- [Battery](side-battery-en.png) · [Wi-Fi](side-wifi-en.png) · [Sound](side-sound-en.png) · [Bluetooth](side-bluetooth-en.png) · [Input source](side-input-sources-en.png) · [Keep Awake](side-keep-awake-en.png)

Dark and compact-state previews: [status dark](status-dark-en.png), [battery dark](battery-dark-en.png), [Wi-Fi dark](wifi-dark-en.png), [sound dark](sound-dark-en.png), [Bluetooth dark](bluetooth-dark-en.png), [Keep Awake dark](keep-awake-dark-en.png), [coding dark](coding-dark-en.png), [Settings dark](settings-dark-en.png), [Projects dark](projects-dark-en.png), [search results](search-en.png), [empty search](search-empty-en.png).

Store/marketing previews: [status + Wi-Fi](../store-screenshots/01-status.png) · [search + sound](../store-screenshots/02-search.png) · [ring preferences](../store-screenshots/03-preferences.png). Regenerate them with `zsh Scripts/render-store-screenshots.sh`.

Intro film: [fusebar-intro.webp](fusebar-intro.webp) shows panels rendered from FuseBar 1.7.0 source with sample data; it is not a screen recording.
