# FuseBar 1.6.3

## Changes

- **Recently used audio outputs first.** The Sound submenu now orders output devices by recent use, with the current output first, instead of strictly by name. Recently used Bluetooth headphones stay near the top even when disconnected, so reconnecting is one click. A Bluetooth device's connected route and paired entry share one history entry, and switches made from macOS Control Center or hardware buttons are counted too. Row positions stay fixed while the menu is open so clicking never moves the row under your pointer, and recency history is stored only on your Mac.
- **More compact menus.** The main popover narrows from 320 to 300 pt (running-app icon cells adjusted to keep the 6-column grid clean), and side submenus narrow from 300 to 276 pt. Side menus still open on the right when there is screen space and automatically flip to the other side near a screen edge.

## Install

Download `FuseBar-1.6.3-macOS.zip`, extract it, and move FuseBar to Applications. Quit an older version before replacing it. Requires macOS 14 or later; supports Apple Silicon and Intel.

## Validation

110 XCTest and 34 Swift Testing checks pass, with localization tests covering English and Simplified Chinese. Release builds are Developer ID signed, notarized by Apple, and stapled; the GitHub publication workflow independently verifies signature, Team ID, bundle ID, version, architectures, notarization, and bundled language resources before publishing. Updated panel widths were checked as offscreen native view renders with sample data; live menu-bar placement and real Bluetooth audio hardware switching were not re-run in a full manual pass for this release.
