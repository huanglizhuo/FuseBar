Canonical: https://fusebar.clothpath.com/switch-audio-output-mac/

Updated: 2026-12-30

# How to switch the sound output on a Mac

By [Huang Lizhuo](https://github.com/huanglizhuo) · Updated December 30, 2026

**Short answer**: Click Control Center in the menu bar, click Sound, and pick a device. You can also choose one in System Settings > Sound > Output. FuseBar, a free menu bar app, additionally lists paired Bluetooth headphones that are not connected yet and connects and switches in one step.

## Switch from Control Center

1. Click the Control Center icon in the menu bar.
2. Click Sound.
3. Choose the output, for example your AirPods.

To keep a Sound icon in the menu bar, open System Settings > Menu Bar (Control Center on older macOS), and set Sound to show all the time or only when active.

## Switch in System Settings

Open the Apple menu > System Settings > Sound, click Output, and select a device. The list includes built-in speakers, devices in the headphone port, USB speakers and AirPlay devices. A Bluetooth headset that does not appear can be connected first under System Settings > Bluetooth.

## Switch with FuseBar

1. Click the FuseBar ring, then open the Sound row.
2. Pick an entry under Output Devices. A paired Bluetooth audio device that is not connected shows a Connect button.
3. FuseBar connects it, waits for macOS to offer it as an output, then switches, showing each stage.

![FuseBar panel with the Sound side menu listing output devices (sample data)](https://fusebar.clothpath.com/assets/img/side-sound.webp)

The Sound side menu, shown with sample data.

Recently used outputs come first, and rows stay put while the menu is open. Bluetooth access is optional in FuseBar, but without it paired devices that are not connected cannot be listed.

## Switch by typing

Type part of a device name in FuseBar's search box. Each sound result says what Return will do: Switch output, Connect output, or Current output. You can record a quick-open shortcut in FuseBar's settings so the whole switch happens from the keyboard.

## Limits

- FuseBar changes the media output. System alert sounds keep their existing output setting.
- Some external devices have no software volume. The slider is disabled, and you adjust volume on the device itself.
- A headset has to be paired with the Mac already, powered on and nearby.
- FuseBar needs macOS 14 or later.

## Built-in controls and FuseBar

| Task | macOS | FuseBar |
| --- | --- | --- |
| Pick an available output | Control Center or Sound settings | Sound menu or search |
| Paired headset not yet connected | Connect in Bluetooth settings or Control Center, then check the output | One click or Return |
| Install anything | No | Yes, a free app |

## Common questions

### How do I switch my Mac's sound to AirPods?

Click Control Center in the menu bar, click Sound, and choose your AirPods. If they are paired but not listed, connect them in System Settings > Bluetooth, or choose them in FuseBar's Sound menu.

### Can I change the Mac audio output with the keyboard?

With FuseBar, yes: press your quick-open shortcut, type the device name and press Return. You record the shortcut yourself; none is set by default.

### Why is the volume slider greyed out on my Mac?

Some output devices do not offer software volume control. Use the volume control on the device. FuseBar says so under its slider.

### Does switching in FuseBar move system alert sounds too?

No. It changes media output only; alerts keep their existing setting.

## Sources

macOS steps were checked against Apple's pages on 2026-12-30.

- [Apple: Set up AirPods with your Mac](https://support.apple.com/108786)
- [Apple: Change the sound output settings on Mac](https://support.apple.com/guide/mac-help/mchlp2256/mac)
- [Apple: Turn your Mac volume up or down](https://support.apple.com/guide/mac-help/mchl1f98810b/mac)
- [Apple: Connect a Bluetooth device with your Mac](https://support.apple.com/guide/mac-help/blth1004/mac)

[Download FuseBar for macOS](https://github.com/huanglizhuo/FuseBar/releases/download/v1.6.3/FuseBar-1.6.3-macOS.zip)

## Related pages

- [Keep a Mac awake](https://fusebar.clothpath.com/keep-mac-awake/)
- [Apps without the Dock](https://fusebar.clothpath.com/switch-apps-without-dock/)
- [Open apps by typing](https://fusebar.clothpath.com/open-mac-apps-by-typing/)
- [FuseBar vs Bartender](https://fusebar.clothpath.com/fusebar-vs-bartender/)
- [FuseBar home page](https://fusebar.clothpath.com/)
