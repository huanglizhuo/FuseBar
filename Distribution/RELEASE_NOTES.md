# FuseBar 1.6.1

## Changes

- **Keep Awake now works like Caffeine.** While a session runs, the screen stays on and the Mac stays awake. Before, Keep Awake blocked only system idle sleep, so the display still turned off and locked, which made it look like Keep Awake had stopped. It now holds the same assertion as `caffeinate -d`. There is no setting for this. Closing the lid still sleeps the Mac.

## Install

Download `FuseBar-1.6.1-macOS.zip`, extract it, and move FuseBar to Applications. Quit an older version before replacing it. Requires macOS 14 or later; supports Apple Silicon and Intel.

## Validation

106 XCTest and 28 Swift Testing checks pass on macOS 26.6. On this Mac, `pmset -g assertions` shows FuseBar holding `PreventUserIdleDisplaySleep` after launch. Whether the screen stays on beyond the display-sleep timeout, and whether the screen saver is blocked, have not yet been confirmed on hardware. The GitHub publication workflow requires Developer ID signing, notarization and independent verification before publishing.
