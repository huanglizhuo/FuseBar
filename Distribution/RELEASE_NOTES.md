# FuseBar 1.6.0

## New

- **Keep Awake (`caffeinate`).** Prevent idle sleep indefinitely, for 1 or 5 hours, or until a set time. Pick a duration to start; pick Off to stop. While it runs, the orb shows a cup badge and the row shows the time left. Your choice is remembered and resumes on the next launch. It stops on its own if the Mac runs hot. Keep Awake blocks idle sleep only; closing the lid still sleeps the Mac. `open "fusebar://awake/stop"` ends a session (there is no link to start one).
- **Continuous app switching.** Switching apps from the running-apps grid with ⌘1–⌘9 or a click now keeps the menu open, so you can keep switching. While the menu is open, ⌘1–⌘9 work even when the switched-to app is in front, and Escape closes the menu. These keys are released as soon as the menu closes. No new permissions are required.

## Fixes

- Side submenus now resize to their content, so long panels are no longer cut off at the bottom.
- Internal cleanup of the status panels and orb rendering with no intended visible change.

## Install

Download `FuseBar-1.6.0-macOS.zip`, extract it, and move FuseBar to Applications. Quit an older version before replacing it. Requires macOS 14 or later; supports Apple Silicon and Intel.

## Validation

106 XCTest and 28 Swift Testing checks pass on macOS 26.6. Continuous switching hot keys while another app is frontmost, and idle-sleep blocking with the display asleep, have not yet been confirmed on hardware. The GitHub publication workflow requires Developer ID signing, notarization and independent verification before publishing.
