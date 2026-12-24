# FuseBar 1.6.2

## Changes

- **Low-battery indicator.** On battery power below 20%, the menu bar icon now defaults to a red percentage with an exclamation mark (for example, `15%!`) without a battery frame. A new Settings switch restores the red ring and low-battery percentage suffix behavior.
- **Clearer main panel.** Status rows use consistent icon sizes and chevrons. Sound now shows as a regular status row with its device name plus a separate mute, slider, and volume-percentage row, so device names are no longer cut in the middle. Search adds a magnifying glass and clear button, keeps result action labels on one line, announces the action to VoiceOver, and replaces misleading keyboard hints on empty searches with a helpful empty state.
- **Consistent side menus.** Battery, Wi-Fi, Bluetooth, Sound, Input Source, and Keep Awake share the same header and system-settings footer. Device icons use subtle backgrounds instead of large solid-blue circles. Bluetooth Connect/Disconnect actions look like clear action buttons. Selected Bluetooth audio outputs now show a checkmark instead of a stale "Connect" label, and duplicate error banners in the Sound menu are gone.
- **Cleaner Settings and project editor.** Settings uses an embedded segmented switcher and grouped native rows with switches, in a resizable window. The project editor shows every field label, selected project state, a prominent Save button that reports validation errors inline, a Saved confirmation, and a separate destructive Remove action.
- **Guide, coding layout, and screenshots.** Onboarding and the Files page have a single back-navigation header. Coding status buttons and project action buttons are evenly sized. Repository README previews and store marketing screenshots are refreshed from current views, the broken store-screenshot generator is fixed, and previews now cover Battery, Keep Awake, dark Settings, and more side-menu compositions.

## Install

Download `FuseBar-1.6.2-macOS.zip`, extract it, and move FuseBar to Applications. Quit an older version before replacing it. Requires macOS 14 or later; supports Apple Silicon and Intel.

## Validation

110 XCTest and 29 Swift Testing checks pass. Release builds are Developer ID signed, notarized by Apple, and stapled; the GitHub publication workflow independently verifies signature, Team ID, bundle ID, version, architectures, notarization, and five-language resources before publishing. UI previews were checked as native view renders with sample data; live menu-bar placement and real Wi-Fi, Bluetooth, and audio hardware actions were not re-run in a full manual pass for this release.
