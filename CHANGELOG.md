# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project follows
[Semantic Versioning](https://semver.org/). Release notes on GitHub are built from this file
(`scripts/release-notes.sh`), with a Spanish summary from `docs/release-notes/<version>.es.md`.

## [Unreleased]

### Added
- `make release-local`: plan B to build, verify and publish the macOS files of a release from a Mac when GitHub has no macOS runner available. CI workflows can be run by hand and have a 30-minute limit.
- **Headsets** (macOS): Cheddar now shows wireless headsets next to mice and keyboards, with a headphones icon in the cards, the menu bar, Preferences and the launch animation, and a **Headsets** group in **Devices**. Like keyboards, headsets are **read-only**: *Configure…* only has the **Battery** tab. Other devices whose name says headset or headphones are shown as headsets too.
- **HyperX headsets** (macOS): **Cloud Flight Wireless** (`0951:1723`, ✅ verified on real hardware by [@Perrogamer777](https://github.com/Perrogamer777); `0951:16C4` 🧪) and, experimental, **Cloud II Wireless** (`03F0:0696`, `03F0:018B`), **Cloud Alpha Wireless** (`03F0:098D`) and **Cloud III S Wireless** (`03F0:02CC`). The Cloud Flight reports its battery voltage: charging is detected from it 5–10 s after plugging in the cable, and while it charges the level shown is the last one read before charging (or `--`), never a made-up 100 %.
- `--print` adds `· headset` to headset lines and prints `level unknown` instead of a percentage for a reading without a level (a Cloud Flight that is charging).
- **The menu comes alive** (macOS): every time the menu bar menu opens, the devices slide in one after another and their cheese wheels fill up while the percentage counts up to the real value. **Reduce motion** shows the final values right away.
- **Charging bolt** (macOS): while a device charges, the menu shows a green bolt next to it (with **Charging** when it's the device on top), and the menu bar icon gets a small bolt. While the menu is open the bolt on top breathes (still with **Reduce motion**). A charging device without a known level yet shows `--` with the bolt.
- **Cheese wheel menu** (macOS): what's left of the wheel is the battery that's left. The menu bar menu opens with the device to charge first (it has a level, isn't charging and has the lowest percentage), with a big wheel, its name, the percentage and its status; below, **By level** lists the other devices in compact rows with a small wheel, lowest first and those without a reading last. Clicking a device opens its configuration.

### Changed
- The launch animation shows the icon of the primary device's kind (headphones, keyboard…) instead of always a mouse.
- macOS: The menu bar bolt replaces the `⚡︎` that followed the percentage; in the **Text only** style it goes before the percentage. VoiceOver reads the real percentage and "charging", not the value counting up.
- macOS: The cheese wheel menu replaces the menu's device cards. The menu's actions (**Open Cheddar**, **Refresh now**…) no longer have icons, and a long device name wraps onto more lines instead of being cut.
- macOS: The menu bar icon style **Cheese wheel** replaces **Device with level** (the saved setting carries over): a wheel cut down to the level for every kind of device, only its outline without a reading and red when critical. Headsets draw their level too, so they don't force the percentage next to the icon. Next to the wheel the charging bolt is green.
- macOS: Charging is only shown for a fresh reading (menu bar, Dock menu, menu and main window card): a headset turned off while charging no longer keeps the bolt.

## [1.4.0] - 2026-12-11

### Added
- **Keyboards**: Cheddar now shows keyboards next to mice, with a keyboard icon in the cards, the menu bar (macOS), the Dock menu and notifications. The **Devices** section groups them by type (Mice, Keyboards) when there are both. Like mice, keyboards are **read-only**: Cheddar never changes their settings.
- **Bluetooth keyboards** (macOS and 🧪 Windows): the battery the system already knows (macOS `BatteryPercent`, Windows `DEVPKEY_Bluetooth_Battery`), the same one shown in the Bluetooth menu, now also covers keyboards (Keychron, Logitech MX Keys, Apple Magic Keyboard, NuPhy, Lofree… when they're connected over Bluetooth). Nothing is sent to the device.
- **Standard HID battery** (experimental, macOS and 🧪 Windows): a new read-only driver for mice and keyboards that report their battery with the standard HID usages (Battery Strength `0x06:0x20`, or Battery System `0x85` AbsoluteStateOfCharge / RemainingCapacity, plus the Charging bit on macOS). It only uses `GET_REPORT` or waits for the device to send the report; it never sends `SET_REPORT`.
- **Keychron Link receiver** (`3434:D031`) is recognized as a keyboard but its battery isn't supported yet: its card links to [#2](https://github.com/Wachitugo/cheddar/issues/2), where you can help by sharing `--list --verbose`.
- **Low battery threshold per device**: *Configure… → Battery* (macOS) or *Device configuration → Low battery alert per device* (🧪 Windows). It's used for the low battery notice, the red and orange colors and the Dock badge / taskbar button; devices without their own threshold keep the general one.
- `--print` adds `· keyboard` to keyboard lines and prints `[Needs data] …` for recognized devices whose battery can't be read yet.

### Changed
- The **Mouse configuration** section is now **Device configuration**, since it also covers keyboards.
- "Show in menu bar" / tray icon: **Automatic (lowest battery)** now picks between mice and keyboards.
- Texts that said "mouse" where any device applies now say "device" (empty states, tooltips, `--print`). The menu bar icon style **Mouse with level** is now **Device with level** and draws a keyboard when the device shown is a keyboard.
- 🧪 Windows: when a device exposes several HID collections, the driver with the highest priority wins (same rule as macOS), instead of the first collection found.

## [1.3.1] - 2026-12-11

### Changed
- 🧪 Windows: the taskbar widget's **Start of the taskbar** position is only offered when the taskbar icons are centered (Windows 11); with left-aligned icons (or on Windows 10) there is no free space there, so it uses **Next to the notification area**.

### Fixed
- 🧪 Windows: the taskbar widget's text was far bigger than the taskbar clock. It now uses the clock's font and size (9 pt, scaled once by the taskbar's DPI), a 16 px mouse and is only as wide as its content.
- 🧪 Windows: the taskbar widget could be drawn over the Start button and app icons. It now reads the taskbar buttons (UI Automation) and hides instead of covering Start, search, app or tray buttons; the tray icon and the taskbar button keep showing the battery.

## [1.3.0] - 2026-12-11

### Added
- **Main window on macOS**, like the Windows version: a sidebar with **Devices** (a large card per mouse with battery, level bar, charging state, last reading, Verified/Experimental status and **Configure…**), **Tools** (Measure DPI and polling rate), **Mouse configuration**, **Preferences** and **About** (version, updates, Ko-fi and community testers). It remembers its size and position, follows light/dark mode, and has a **Refresh now** button (⌘R) in the toolbar.
- macOS: **Cheddar in the Dock while the window is open**: Cheddar appears in the Dock while its window is open and leaves it when you close the window (or press ⌘Q), staying in the menu bar. Right-clicking the Dock icon shows the primary mouse's battery, **Open Cheddar** and **Refresh now**. New **Preferences → General → Dock → Dock icon** option: **Only while the window is open** (default), **Always** or **Never** (menu bar only, as in 1.2).
- macOS: **Low battery on the Dock icon**: a badge with the primary mouse's percentage when it's at or below the low battery threshold and not charging. It can be turned off with **Show low battery on the Dock icon**.
- macOS: **Keep in Dock**: with the Dock icon set to **Always**, *Preferences → General → Dock* can pin Cheddar in the Dock (so the icon stays after quitting) or remove it. It only changes the Dock when you click (the Dock reloads for a second).
- macOS: App menus (Cheddar, Edit, View, Window) while Cheddar is in the Dock, with the usual shortcuts (⌘, ⌘W, ⌘M, ⌘Q, copy and paste).
- 🧪 **Windows: battery on the taskbar button**: Cheddar's taskbar button shows a colored progress bar (green, yellow when low, red when critical) and a badge with the primary mouse's percentage. On by default (*Preferences → Taskbar*).
- 🧪 **Windows: pin the icon**: if Windows hides Cheddar's icon behind the **^** arrow, Cheddar explains how to pin it (one-time notice, a banner in **Devices** and *Preferences → Taskbar → How to pin it*), with a button that opens the taskbar settings.
- 🧪 **Windows: "Minimize to the taskbar"** option when closing the window, so the button with the battery stays in sight.
- 🧪 **Windows: experimental taskbar widget** (off by default): a small mouse icon and percentage drawn on the taskbar next to the tray. It hides in full-screen apps and with an auto-hidden taskbar. It isn't an official Windows API, so it may misplace itself with some taskbar layouts.
- README: **Always in sight** paragraph and taskbar capture in the Windows section.
- README: **Main window** section with light and dark previews (`make previews`).

### Changed
- macOS: Opening Cheddar by hand opens the main window after the launch animation. When it starts at login or with `--background` it doesn't open the window (it appears in the menu bar and, with **Always**, in the Dock). Opening Cheddar again from Finder or Spotlight brings the window to the front.
- macOS: Closing the window never quits Cheddar: it keeps reading the battery from the menu bar.
- macOS: **⌘Q keeps Cheddar in the menu bar**: ⌘Q (Cheddar → Quit Cheddar) and Dock → Quit close the window instead of quitting (and, by default, take Cheddar out of the Dock), so the battery stays in the menu bar; the first time, a bubble under the menu bar icon explains it. **Quit Cheddar** in the menu bar menu (⌥⌘Q) really quits, and so do log out, restart, shut down and installers. A new **⌘Q keeps Cheddar in the menu bar** switch in *Preferences → General* (on by default) brings back the classic behavior.
- macOS: The menu bar menu is shorter: mouse cards, **Open Cheddar** (⌘O), **Refresh now** (⌘R), **Measure DPI…** (⌘D), **Preferences…** (⌘,), **Check for Updates…** and **Quit Cheddar**. Configure…, Measure DPI… and Preferences… open the matching section of the main window instead of separate windows.
- macOS: The **About** section replaces the About block in Preferences.
- 🧪 Windows: sharper tray icon: big bold digits drawn at the taskbar's DPI, contrast chosen from the taskbar's actual color and a level bar; redrawn when the theme, DPI or Explorer change. **Number** is now the default icon style.
- Windows version is now 1.3.0, the same as macOS.

### Fixed
- Windows: UI updates (tray icon, window) could run off the UI thread, so the icon didn't always refresh.
- Windows: closing the window could close the taskbar widget instead.

## [1.2.1] - 2026-12-11

### Added
- 🧪 **Windows installer**: `Cheddar-Setup.exe` (x64) and `Cheddar-Setup-arm64.exe`. It installs **for your user only, without administrator rights**, in `%LOCALAPPDATA%\Programs\Cheddar`, adds Cheddar to the Start menu (optional desktop shortcut), can start it with Windows, closes the running copy when updating and appears in **Settings → Apps → Installed apps** to uninstall it. The wizard is in English, Español, Português (Brasil) and 简体中文. The portable zips are still published.
- 🧪 **Main window on Windows**: Cheddar is now an app with a window instead of living only in the tray menu. Sections: **Devices** (a card per mouse with battery, level bar, charging state and last reading), **Tools** (Measure DPI and polling rate), **Mouse configuration** (hardware settings and how to help enable them), **Preferences** and **About**. It follows the Windows light/dark theme, remembers its size and position, and closing it keeps Cheddar in the tray (or exits, as you prefer). Opening Cheddar again brings the window to the front; when it starts with Windows it stays in the tray. The tray menu is now short: Open Cheddar, Refresh now and Exit.
- **Animated startup screen** (Windows and macOS): the Cheddar icon fills with cheese while the first battery reading finishes (1–2 s). Click or Esc skips it, it isn't shown when Cheddar starts with the system, it respects reduced motion, and it can be turned off in **Preferences → General**.
- ✅ **Attack Shark X8 Plus verified** on real hardware by [@FCollante](https://github.com/FCollante) ([#1](https://github.com/Wachitugo/cheddar/issues/1)). Verification is now per model: the Attack Shark driver stays experimental, but a reading from an X8 Plus on the `1D57:FA60` receiver is shown as **Verified** (macOS and Windows).
- README: **Launch animation** section and a **Community testers** section.

### Changed
- The identified model name is shown first, in the menu, Preferences, tooltips, notifications and `--print`: `[Verified] Attack Shark X8 Plus (Attack Shark, 1D57:FA60): 100% · receiver: 2.4G Wireless Device` instead of the receiver's name.
- Windows: the Attack Shark driver now has the same receivers (`FA62`, the `FF00:0001` collection of `FA65`), wired PIDs, `43` frames and model table as macOS.
- On Windows, the update notice offers the installer to installed copies and the zip to portable copies (and the ARM64 file on ARM PCs).
- README: Windows download button points to the installer, and a new step for the macOS permission prompt (`tccutil reset`) when toggling the switch doesn't help.

## [1.2.0] - 2026-12-10

### Added
- **New brands and models** 🧪 (read-only, with the frames cited in the tests):
  - **Compx receivers**: extended Pulsar table (TenZ, 4K, 8K Link; the model behind the receiver is read from the mouse), VXE MAD R / R1 SE+, ATK (X1 Ultimate, A9 Ultimate / SE / Air+, Dragonfly A9 NB Ultra, U2 Ultra), LAMZU Thorn 4K, VGN (F1, F2, Y2, UFO and the `391D` MasterGT / Turbo series), Zaopin Z2 1K, HATOR Quasar 3 / Pulsar 3, Redragon M991 / M916 Pro / M913, Corsair Sabre v2 Pro, AJAZZ AJ199 4K / AJ179 V2, Scyrox, Cougar, Kysona, Pwnage Symm 3, CHERRY XTRFY, ENDORFY, HECATE and more.
  - **Attack Shark X8 series**: X8 SE, X8 Plus and X8 Pro with the Xenta receiver (`1D57:FA60`, `FA62`, `FA65`) and the X8 Pro wired (`1D57:2126`), with their model names; X8 Ultra / R11 Ultra with the shared Compx 8K receiver (`3554:FB44`) or wired (`3554:FB43`). Attack Shark R5 Ultra, R6, R8 and M5 Ultra (`373E`).
  - **Rongyuan / ROYUAN**: 88 2.4G receivers (Akko, MonsGeek, Epomaker, Dareu, Attack Shark R3…).
  - **AJAZZ** AJ139 V2 MC (and VGN Dragonfly 3 Pro), AJ200 / AJ200P and the wired AJ179 V2 MAX / AJ159P (XCTECH, with checksum and link state).
  - **HyperX** Haste 2 Mini, Haste 2 Core, Saga Pro and Pulsefire Dart; **Ninjutso** Ten / Ten Air, Sora V2 and **Sprime** PM1; **Darmoshark** M3 PRO (with charging state); **Pulsar** X2 V3 Mini; **Hitscan** Hyperlight; **Glorious** series 2.
  - **WLmouse**, **G-Wolves**, **Endgame Gear** XM2we, **DAREU** A950, **Fantech** Helios Go XD5, **Redragon** Invader Pro, **VAXEE**, **BenQ ZOWIE**, **Finalmouse** UltralightX, **Keychron** M5 / Ultra-Link 8K, **ASUS** ROG / TUF, **Cooler Master** MM712 / MM731, **CHERRY** MX 3.0S, **Machenike** L7 and **MSI** VERSA PRO / VERSA 300 Elite / Clutch GM31.
- **Update notices**: Cheddar checks GitHub Releases when it opens and once a day. When there's a new version, **🎉 Update available** appears at the top of the menu (with a dot on the menu bar icon) and a window shows the release notes with *Download*, *Later* and *Skip this version*. One notification per version if notifications are allowed. **Check for Updates…** in the menu and an automatic-check option in Preferences. The only network connection is to `api.github.com` and it can be turned off; no data about you or your mouse is sent.
- 🧪 **Cheddar for Windows (beta)** in `windows/` (.NET 8, WinForms): system tray app with the **same read-only drivers** as macOS, Bluetooth battery, low battery alerts, preferences, start with Windows, Measure DPI and polling rate with Raw Input, update notices and a command-line mode in the same `Cheddar.exe`. Published as `Cheddar-Windows.zip` (x64) and `Cheddar-Windows-arm64.zip` as part of the same release.
- **The app speaks your language**: English, Español, Português (Brasil) and 简体中文 on macOS and Windows. It follows the system language, and **Preferences → General → Language** lets you choose another one and restart Cheddar.
- **Multilingual documentation**: README, CONTRIBUTING, the Windows tester guide and the driver guide in English, Spanish, Portuguese and Simplified Chinese, with a language selector on every page; English Code of Conduct (Contributor Covenant 2.1), security policy and protocol documentation.
- **Bilingual issue forms** (English / Spanish) for new devices, bugs and Windows beta tests.
- Permission notices for *Input Monitoring* and *Accessibility* now show the exact steps, **Show Cheddar in Finder** and **Restart Cheddar** buttons, and update by themselves when the permission is granted.
- `--list` shows every collection of each interface and `--list --verbose` prints the report descriptor; `--check-updates` shows the local and latest versions.
- Tests: a registry check that fails if two specific drivers claim the same VID:PID collection, an HID descriptor fixture of the Attack Shark X8 Plus, a localization check (`scripts/check-localization.sh`) and a link checker for the documentation (`scripts/check-links.sh`).
- Release notes with a Spanish summary (`scripts/release-notes.sh`, `docs/release-notes/`).

### Changed
- The command-line output (`--print`, `--list`…) and driver names are now in English, so issue reports look the same for everyone.
- The AJAZZ SONiX 8K driver becomes **RongyuanDriver** (same `ajazz-sonix-8k` id, preferences are kept). The `3151:402D` receiver is named after the product: "AJAZZ 2.4G 8K" → AJ159 Pro, "2.4G Wireless Mouse" → Attack Shark R3. `3151:4026` (wired mouse without a battery query) was removed.
- 🧪 **Logitech**: receivers detected by PID (Lightspeed, Unifying, Nano, Bolt), PRO X3 (`C54F`/`C0A9`) on `FF43`, HID++ 1.0 battery registers (`0x0D`/`0x07`) and levels from the flags of feature `0x1004`.
- 🧪 **Razer**: transaction ID `0x80` (Mamba Wireless) is also tried.
- Attack Shark Xenta driver: more model codes (X3 Pro, X3, X1, X11 SE/Pro, G3, G3 Pro, V3, X6), `0x43` frames, the wired mouse (`FA55`, `2155`) and the `FF00:0001` vendor collection of one `FA65` receiver firmware.
- Releases are signed with a stable self-signed certificate ("Cheddar Self-Signed") when available (`scripts/sign.sh`, `scripts/make-signing-cert.sh`), so macOS keeps the permissions across updates.
- README: compatibility table with a **Source** column, 🔜 entries for Corsair, MCHOSE, Rapoo and G-Wolves (old protocol), and credits with licenses.

### Fixed
- **Secondary HID collections** (issue #1): macOS creates one `IOHIDDevice` per USB interface and only exposes its first collection as "primary", so drivers that use a secondary collection never matched. Every collection in `DeviceUsagePairs` is now evaluated, and for each device the highest-priority driver across all its collections wins. This fixes the **Attack Shark X8 Plus** (`1D57:FA60`, collection `000A` on an interface whose primary collection is `0001:0080`).
- **Logitech** receivers now match on their `FF00:0002` HID++ collection, which is secondary on macOS.
- AULA / Compx keyboard receivers (`3554:FA09`, and `FB40` with 20-byte reports) are no longer taken for Compx mice.
- AJAZZ "2.4G 8K" receiver: the parser understands the slot-based `0xF7` response (keyboard / mouse / asleep) and still rejects the transient `05 AD 04` frame.
- The **Allow** button of the permission notices did nothing when macOS had already asked once: Cheddar now opens System Settings with inline steps, rechecks the permission every 2 seconds and when the app becomes active.
- Permissions were lost on every update because of the ad-hoc signature; releases now use a stable signature when the certificate is configured.
- Windows: the zip version matches the release (1.2.0), so the update checker doesn't announce the installed version as new.

## [1.1.0] - 2026-12-10

### Added
- Experimental drivers (battery read-only):
  - 🧪 **SteelSeries** (`1038`): Aerox 3/5/9 Wireless and Prime (Mini) Wireless (`0x92`/`0xD2` command), Rival 3 Wireless (Gen 1 and 2) and Rival 650 Wireless (`AA 01` command).
  - 🧪 **HyperX** (`03F0`): Pulsefire Haste Wireless (`0x51` heartbeat) and Pulsefire Haste 2 Wireless (NGENUITY `50 02` protocol).
  - 🧪 **Glorious** Model O/O-/D/D- Wireless (`258A`) and **LAMZU Maya X** (`373E`): Sinowealth query through a feature report.
  - 🧪 **Compx receivers** (report `0x08`, command `0x04`): Pulsar, VXE / ATK, LAMZU Atlantis, VGN Dragonfly, Zaopin Z2, Teevolution Terra Pro and a generic driver for other `3554`/`373B`/`3710` receivers.
  - 🧪 **Ninjutso** Sora V3 (`093A`) and **Darmoshark** with the Nordic receiver (`1915`).
- Tests for the new parsers with frames cited from their sources.
- **Measure DPI** (⌘D in the menu and in *Configure… → Performance*): measures the real DPI from the sensor's raw counts and a known distance (5/10/15 cm or 2/4/6 in), averaging several measurements. It asks for *Input Monitoring* only when used. The last measured DPI is saved per mouse.
- `--measure-dpi [cm]` command-line option.
- **Software settings** for any mouse (Preferences → Mouse and the *Cheddar settings* tab in *Configure…*), with **Restore system defaults**:
  - **Measure polling rate** (average, peak and nearest standard rate).
  - **Turn off acceleration**, pointer acceleration curve and sensitivity (IOKit `IOHIDServiceClientSetProperty`, no permissions). Restored on quit.
  - **Buttons 3, 4 and 5**: Back, Forward, Mission Control, Show Desktop, Launchpad, Switch app, a custom shortcut or Disabled (requires Accessibility).
  - **Scroll**: reverse on the mouse only, speed and linear scrolling (requires Accessibility).
- [Capture a protocol](CONTRIBUTING.md#capture-a-protocol) guide.
- **DMG installer** (`make dmg`): `Cheddar.dmg` with background, arrow and Applications shortcut. **Download for macOS** button in the README.
- Releases publish `Cheddar.dmg` and `Cheddar-macOS.zip` with **stable names**, so the `releases/latest/download/…` link always points to the latest version.

### Changed
- *Configure…*: hardware settings no longer just say "Coming soon". They show whether the protocol is documented or missing, link to how to help and show the measured DPI and polling rate with a **Measure** button.
- Preferences organized in tabs (*General* and *Mouse*).
- The release zip is now called `Cheddar-macOS.zip` (previously `Cheddar-x.y.z.zip`).
- The README installation section now puts the DMG first; building from source remains an option for developers.

## [1.0.0] - 2026-12-10

### Added
- Menu bar app with the battery percentage of gaming mice and its own icon (a mouse that fills up with the charge).
- Multi-brand driver architecture (`BatteryDriver`, `DriverRegistry`) with hot-plug detection (`DeviceManager`).
- Drivers:
  - ✅ AJAZZ "2.4G 8K" (`3151`), verified with the AJ159 Pro (`3151:402D`).
  - ✅ macOS native battery for Bluetooth mice (`BatteryPercent`).
  - 🧪 AJAZZ Compx (`248A`), AJAZZ XCTECH (`249A`), Attack Shark Xenta (`1D57`), Logitech HID++ 2.0 (`046D`) and Razer (`1532`).
- Menu with one card per mouse, an "Experimental" badge and an empty state with a link to report devices.
- Preferences: devices, primary mouse, experimental drivers, interval, icon style, percentage, threshold, notifications and login item.
- Low battery notification (one per mouse, re-armed after recovering).
- Configuration architecture (`ConfigurableDriver`, `MouseConfig`, `ConfigChange`) and a per-device **Configure…** window, disabled until protocols are verified.
- Command-line mode: `--print`, `--list` and `--help`.
- Parser and timeout tests (`make test`), generated previews (`make previews`), CI on GitHub Actions and protocol documentation.

[Unreleased]: https://github.com/Wachitugo/cheddar/compare/v1.3.1...HEAD
[1.3.1]: https://github.com/Wachitugo/cheddar/compare/v1.3.0...v1.3.1
[1.3.0]: https://github.com/Wachitugo/cheddar/compare/v1.2.1...v1.3.0
[1.2.1]: https://github.com/Wachitugo/cheddar/compare/v1.2.0...v1.2.1
[1.2.0]: https://github.com/Wachitugo/cheddar/compare/v1.1.0...v1.2.0
[1.1.0]: https://github.com/Wachitugo/cheddar/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/Wachitugo/cheddar/releases/tag/v1.0.0
