# FuseBar 1.7.0

## Changes

- **New Energy panel.** See how much power your Mac is drawing and which eight apps use the most CPU energy, averaged over the last minute. Expand an app to see its processes. Up to three suggestions point out apps that keep using a lot of energy or are keeping your Mac awake.
- **Quit from the panel.** Quit an app with one click. Force Quit and ending a single process ask first. Nothing is ever quit automatically, and system processes have no quit button.
- **Light on energy itself.** FuseBar measures apps only while the Energy panel is open. There is no background sampling and no history.
- **Side menus release their content when closed**, so nothing in them keeps running.

## No longer sandboxed

FuseBar no longer uses the macOS App Sandbox. The sandbox hides other apps' energy use and blocks quitting them. FuseBar still makes no network requests of its own, and Bluetooth and Location remain optional. Energy readings stay in memory and are never saved or uploaded. See the [privacy policy](https://github.com/huanglizhuo/FuseBar/blob/main/docs/PRIVACY.md).

Your settings are copied to the new location the first time you open this version. The old copy is left in place.

## Limitations

- App figures cover CPU energy only. macOS does not say how much of the display's or GPU's power belongs to each app.
- Whole-Mac power updates about once a minute and is shown as unknown on Macs without a battery.
- Processes belonging to the system or other users cannot be read.

## Install

Download `FuseBar-1.7.0-macOS.zip`, extract it, and move FuseBar to Applications. Quit an older version before replacing it. Requires macOS 14 or later; supports Apple Silicon and Intel.

## Validation

118 XCTest and 34 Swift Testing checks pass, with localization tests covering English and Simplified Chinese. Upgrading from 1.6.2 with real settings was checked on one Apple Silicon Mac running macOS 26: settings, Location permission and Bluetooth access carried over. The panel was checked as offscreen native renders, and quitting was checked with test apps. Clicking through the live menu, Intel Macs and Macs without a battery were not tested.
