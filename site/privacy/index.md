Canonical: https://fusebar.clothpath.com/privacy/

Updated: 2026-12-31

# FuseBar Privacy Policy

Effective November 1, 2026. Last updated 2026-12-31. Developer: Huang Lizhuo.

FuseBar is a free macOS menu bar utility. It has no account, advertising, analytics SDK, or developer-operated backend. FuseBar does not collect or transmit your battery, Wi-Fi, Bluetooth, audio, or location information to the developer or third parties.

## Information processed on your Mac

FuseBar reads battery and charging status (including the system's time-remaining estimate and Low Power Mode state), Wi-Fi connection and signal status, and audio output status to display them locally. It can adjust output volume and mute when supported, and select the default media output device. Preferences are stored locally using macOS UserDefaults.

Bluetooth access is optional and used to show paired devices and to connect or disconnect them when you click. FuseBar does not scan for or pair devices. For Bluetooth audio devices, system display names are matched by exact device identifiers and cached in local preferences so renamed headphones keep their display name while disconnected. This cache stays on your Mac and entries are removed when the device no longer appears in the paired list.

Location permission is optional and used because macOS restricts access to Wi-Fi network names and scans. Network scanning only starts when you request it. You can explicitly request a Wi-Fi power change or connection to a supported network. Wi-Fi passwords are used for the current connection attempt and are not saved by FuseBar or included in its logs. FuseBar does not request location coordinates or start location updates. Declining optional permissions leaves the other status features available.

FuseBar displays your running applications; it does not keep pinned or favorite apps. File and folder shortcuts are added through the macOS file picker. Their display names and security-scoped bookmarks are stored on your Mac; FuseBar does not upload their paths or contents. Removing a shortcut does not delete the original file.

You can revoke permissions in System Settings and disable launch at login in the app or macOS settings. FuseBar does not automatically hide other menu bar icons.

## Keep Awake

Keep Awake only holds a standard macOS idle-sleep assertion while a session runs. It installs no helper, changes no system settings, and keeps its choices (duration) in local preferences. The `fusebar://awake/stop` link can only stop a session; no link can start one.

## External links and support

Opening support, privacy, or release links launches your browser; FuseBar does not check for updates in the background. GitHub and Apple operate their own services under their own privacy policies. If you contact support or post a GitHub issue, information you voluntarily provide is used to respond to your request. GitHub issues are public; do not include passwords or sensitive personal information.

## Coding workspace preferences

FuseBar stores optional keyboard shortcut settings and user-created project names, folder bookmarks, and preview/repository URLs locally in app preferences. Application search reads common application directories on demand and does not index project file contents. Unified search also uses file shortcuts you explicitly added and built-in actions. Matching, including pinyin for Chinese names, runs on your Mac; search queries and search history are not saved. Opening a saved web address hands it to your default browser; that browser then connects to the destination you configured. Project entries do not run shell commands or start development servers. A project can also store the bundle identifier of the app you choose to open its folder. Removing a project removes its FuseBar configuration, not its files.

FuseBar reads enabled keyboard input sources, their names and icons, and the current selection locally. When you select an input source, it asks macOS to switch to it. FuseBar does not read keystrokes, typed text, or input-method candidates, and does not transmit input-source information.

To sort the app shelf by recent use, FuseBar observes application activation and launch events and stores up to 100 application bundle identifiers in local preferences. It does not store window titles, document contents, or usage durations, and does not upload this ordering.

## Sound connections

The Sound menu can show paired audio devices; clicking one tries a Bluetooth connection and selects the matching media output on this Mac. It does not disconnect headphones automatically or control the keyboard or mouse.

## Energy panel and App Sandbox (version 1.7.0 and later)

While the Energy panel is open, FuseBar reads the path and CPU energy use of processes running under your user account, whether they prevent sleep (including the reason they give macOS), and whether they are playing sound. It does not read audio content. These readings stay in memory, stop when the panel closes, and are never written to disk or uploaded. FuseBar quits an app or ends a process only when you click.

From version 1.7.0 FuseBar does not use the macOS App Sandbox, because the sandbox hides other apps' energy use and blocks quitting them. FuseBar still makes no network requests of its own; Location and Bluetooth remain optional and are used only as described above. On first launch, version 1.7.0 copies FuseBar's settings from its old sandbox container to the standard preferences location. The old file is left in place.

## Data from earlier versions

Earlier versions could store pinned app identifiers and bookmarks (`pinnedApplications`, `applicationBookmarks`) and the identifiers of recently used menu actions (`menuRecentActions`). Current versions neither read nor write these keys; any existing values remain only in FuseBar's local preferences on your Mac.

## Diagnostics

Settings → Diagnostics shows a summary of states and counts for support requests, such as whether Wi-Fi is connected or how many input sources are enabled. It excludes Wi-Fi, device, file and project names, and reports only whether a latest error is present; error text is withheld because it may contain names or paths. The actionable error remains visible inside the app. It is copied to the clipboard only when you click Copy; FuseBar never sends it anywhere.

## This website (December 27, 2026)

This section covers the website fusebar.clothpath.com, not the app. The site uses Cloudflare Web Analytics to see how many visits it gets and how fast pages load. The script reports the page visited, the referring link, country, browser, operating system, device type and load times to Cloudflare. [According to Cloudflare](https://www.cloudflare.com/web-analytics/), it uses no cookies or local storage and does not fingerprint visitors. If you pick a language here, that choice is saved in your browser only.

## Contact

Contact Huang Lizhuo at [lizhuo.huang@outlook.com](mailto:lizhuo.huang@outlook.com), or use [GitHub Issues](https://github.com/huanglizhuo/FuseBar/issues).

Changes to this policy will be published here with an updated effective date.

## More about FuseBar

[Features, privacy and limits](https://fusebar.clothpath.com/#details) · [Questions about FuseBar](https://fusebar.clothpath.com/#faq)

## Related pages

- [Keep a Mac awake](https://fusebar.clothpath.com/keep-mac-awake/)
- [Switch audio output](https://fusebar.clothpath.com/switch-audio-output-mac/)
- [Apps without the Dock](https://fusebar.clothpath.com/switch-apps-without-dock/)
- [Open apps by typing](https://fusebar.clothpath.com/open-mac-apps-by-typing/)
- [FuseBar vs Bartender](https://fusebar.clothpath.com/fusebar-vs-bartender/)
- [FuseBar home page](https://fusebar.clothpath.com/)
