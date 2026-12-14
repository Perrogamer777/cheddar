<div align="center">

**English** | [Español](README.es.md) | [Português](README.pt-BR.md) | [简体中文](README.zh-CN.md)

<img src="docs/images/app-icon.png" width="128" alt="Cheddar icon">

# Cheddar

**Your gaming mouse battery and settings, in the macOS menu bar.**

Multi-brand, native and no manufacturer drivers.

[![macOS 13+](https://img.shields.io/badge/macOS-13%2B-000000?logo=apple&logoColor=white)](#requirements)
[![Swift](https://img.shields.io/badge/Swift-5.9%2B-F05138?logo=swift&logoColor=white)](https://swift.org)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](LICENSE)
[![No dependencies](https://img.shields.io/badge/dependencies-0-brightgreen)](#how-it-works)
[![Build](https://github.com/Wachitugo/cheddar/actions/workflows/build.yml/badge.svg)](https://github.com/Wachitugo/cheddar/actions/workflows/build.yml)
[![Windows beta](https://github.com/Wachitugo/cheddar/actions/workflows/windows.yml/badge.svg)](https://github.com/Wachitugo/cheddar/actions/workflows/windows.yml)

### Download

<a href="https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar.dmg"><img src="https://img.shields.io/badge/Download_for_macOS-.dmg-FFB020?style=for-the-badge&logo=apple&logoColor=white" alt="Download for macOS (.dmg)"></a>
<a href="https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-Setup.exe"><img src="https://img.shields.io/badge/Download_for_Windows_(beta)-installer_.exe-0078D4?style=for-the-badge&logo=windows&logoColor=white" alt="Download for Windows (beta) — installer"></a>

<sub>macOS 13 or later (Apple Silicon and Intel) · Windows 10/11 <b>beta</b> (installer for x64 · <a href="https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-Setup-arm64.exe">ARM64 installer</a> · <a href="https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-Windows.zip">portable .zip</a>) · <a href="#installation">How to install</a> · <a href="https://github.com/Wachitugo/cheddar/releases">All releases</a></sub>

<img src="docs/images/menu-preview.png" width="420" alt="Cheddar menu with several mice">

<sub>Preview rendered with <code>make previews</code> using sample data.</sub>

</div>

---

Gaming mouse makers (AJAZZ, Attack Shark, Razer…) rarely ship their software for Mac, and macOS doesn't show the battery of mice that use a 2.4 GHz receiver. **Cheddar** 🧀 talks to the receiver directly over HID and shows the percentage in the menu bar, without installing drivers or the manufacturer's background processes.

## Table of contents

- [Features](#features)
- [Compatibility](#compatibility)
- [Platforms](#platforms)
- [Windows (beta)](#windows-beta)
- [Installation](#installation)
- [Usage](#usage)
- [Main window](#main-window)
- [Launch animation](#launch-animation)
- [Preferences](#preferences)
- [Languages](#languages)
- [Updates](#updates)
- [Measure DPI](#measure-dpi)
- [Command line](#command-line)
- [Software settings](#software-settings)
- [Hardware mouse settings (in development)](#hardware-mouse-settings-in-development)
- [How it works](#how-it-works)
- [Troubleshooting](#troubleshooting)
- [Project structure](#project-structure)
- [Roadmap](#roadmap)
- [Contributing](#contributing)
- [Community testers](#community-testers)
- [Credits](#credits)
- [💖 Support the project](#-support-the-project)
- [License](#license)

## Features

- 🖱️ **Multi-brand**: one driver per receiver family (AJAZZ, SteelSeries, HyperX, Glorious, Pulsar, VXE/ATK, LAMZU, Attack Shark, Logitech, Razer, Ninjutso, Darmoshark and Bluetooth mice).
- ⌨️ **Keyboards too**: Bluetooth keyboards (Keychron, MX Keys, Magic Keyboard, NuPhy, Lofree…) and keyboards that report their battery with the standard HID usages, grouped apart from mice, with their own low battery threshold if you want. Read-only, like everything else ([details](#keyboards)).
- 🎧 **Headsets too** (macOS): HyperX (Cloud Flight, Cloud II, Cloud Alpha and Cloud III S Wireless) and Logitech G (G733, G933, G935, G533, PRO, PRO X and PRO X 2) wireless headsets, with a headphones icon and their own group. Read-only, like everything else ([details](#headsets)).
- 📊 **Several mice at once**: one card per device with level, charging state and time of the last reading.
- 🎯 **Its own menu bar icon**: a mouse that fills up with the charge, so it isn't confused with your Mac's battery. It turns red when the battery is low.
- 🔔 **Low battery alert** with a configurable threshold (one notification per mouse, no spam).
- 🎉 **Update notices**: the menu tells you when a new version is out, with its release notes and a download button.
- 🔌 **Hot-plugging**: instantly detects when you connect or disconnect a receiver.
- 😴 **Sleeping mouse**: keeps the last reading and shows it dimmed.
- 📏 **Measure DPI**: works out your sensor's real DPI with a ruler, without manufacturer drivers ([how it works](#measure-dpi)).
- 🔒 **Read-only, no special permissions**: reading the battery doesn't need *Input Monitoring* or an administrator password, and the app only connects to `api.github.com` to check for updates (you can turn it off). It never sends data about you or your mouse. Measurements and the button and scroll settings only ask for permission when you use them.
- 🌍 **In your language**: English, Español, Português (Brasil) and 简体中文, following the system or chosen in Preferences ([details](#languages)).
- 🪶 **Lightweight**: native Swift (AppKit + SwiftUI), universal binary (Apple Silicon + Intel) and zero dependencies.
- ⌨️ **Command-line mode** (`--print`, `--list`) to diagnose and report new mice.
- 🎛️ **Software settings for any mouse**: turn off acceleration, sensitivity, side buttons (Back/Forward, Mission Control, shortcuts…), reverse scrolling on the mouse only and linear scrolling ([details](#software-settings)).
- 📈 **Measure polling rate**: your mouse's real reports per second.
- ⚙️ **Ready to configure the hardware**: the architecture for DPI stages, polling rate and buttons stored in the mouse's memory is in place, and it will be enabled per model as protocols are verified.

<p align="center"><img src="docs/images/statusbar-preview.png" width="420" alt="Menu bar icon styles"></p>

## Compatibility

| Status | Meaning |
|:--:|---|
| ✅ | **Verified**: tested on real hardware |
| 🧪 | **Experimental**: implemented from other projects' documentation, not tested on hardware. [Help us verify it!](#help-verify-your-mouse) |
| 🔜 | **Planned**: contributions welcome |

| Brand | Models / receiver | VID:PID | Status | Source |
|---|---|---|:--:|---|
| **AJAZZ** | AJ159 Pro with the "AJAZZ 2.4G 8K" receiver ¹ | `3151:402D` | ✅ | ajazz-control-center, BatteryTray |
| AJAZZ | AJ159 APEX (8K base) and other SONiX "8K" receivers | `3151:5007`, `3151:*` with "8K" | 🧪 | BatteryTray (Rongyuan receivers) |
| AJAZZ | AJ159 with Compx receiver (wireless / wired) | `248A:5B2F`, `248A:5B2E` | 🧪 | aj159-battery-plasmoid |
| AJAZZ | AJ159P / AJ159 Pro and AJ179 V2 MAX with XCTECH chip (receiver and wired) | `249A:5C2F`; wired `248A:5C2E`, `248A:5D2E` | 🧪 | Ajazz-AJ159P-Linux, HaloBattery, Wireless-Device-Battery-Monitor (facts only) |
| AJAZZ | AJ139 V2 MC (receiver / wired) | `A8A5:2255`, `A8A4:2255` | 🧪 | ajazz-aj139-macos |
| AJAZZ | AJ200 / AJ200P "NL AI" (receivers) | `363C:ED00`, `ED05`, `ED08`, `ED0A`, `ED0C`, `ED1C`, `ED1E`, `ED26`, `FC08`, `FC0A`, `FC0C`, `FC1C`, `FC1E`, `FC26` | 🧪 | OpenMouse mouse-protocol (facts only) |
| AJAZZ | AJ199 4K, AJ179 V2 (Compx receiver) | `3554:F567`, `F514` | 🧪 | Wireless-Device-Battery-Monitor (facts only) |
| Rongyuan / ROYUAN | 2.4G receivers of the Rongyuan family (Akko, MonsGeek, Epomaker, Dareu, Attack Shark R3…) ² | 88 PIDs from `3151`, `0C45`, `05AC`… | 🧪 | BatteryTray |
| **Attack Shark** | X11, X3, X6, R1, V3 Pro, V6, G3 (Xenta receiver; also wired) | `1D57:FA60`, `FA62`, `FA65`; wired `FA55`, `2155` | 🧪 | Attack-Shark-Battery-KDE, attackshark-battery-windows, BatteryTray |
| Attack Shark | **X8 series**: X8 SE, X8 Pro (Xenta / 8K receiver; X8 Pro wired) | `1D57:FA60`, `FA62`, `FA65`; wired `1D57:2126` | 🧪 | BatteryTray, BrimDeck, Wireless-Device-Battery-Monitor (frames) |
| Attack Shark | **X8 Plus** (Xenta receiver, model code `06`) | `1D57:FA60` | ✅ | verified by [@FCollante](https://github.com/FCollante) ([#1](https://github.com/Wachitugo/cheddar/issues/1)) |
| Attack Shark | **X8 Ultra / R11 Ultra** (shared Compx 8K receiver / wired) | `3554:FB44`, `3554:FB43` | 🧪 | rescue-whale, HaloBattery |
| Attack Shark | R5 Ultra, R6, R8, M5 Ultra (Sinowealth) | `373E:0046`, `0047`, `0021`, `0022`, `003A`, `003B`, `0050`, `0051` | 🧪 | HaloBattery, attack-shark-r6-cli (facts only) |
| **Logitech** | Lightspeed (`C539`, `C53A`, `C53D`, `C53F`, `C541`, `C545`, `C547`, `C54D`), Unifying (`C52B`, `C532`), Nano (`C52F`, `C534`, `C531`…), Bolt (`C548`) and PRO X3 (`C54F`, `C0A9`) receivers: G Pro X Superlight 1/2, G502 X, G305, G703/G903, MX Master 3/3S, MX Anywhere… | `046D:*` | 🧪 | Solaar (facts only), HaloBattery |
| Logitech | **G headsets** (USB dongle, HID++): G733 (`0AB5`, `0AFE`, `0B1F`), G933 (`0A5B`), G935 (`0A87`), G533 (`0A66`), G PRO (`0AA7`), G PRO X (`0AAA`, `0ABA`), G PRO X 2 (`0AFB`, `0AFC`) | `046D:*` (collection `FF43:0202`) | 🧪 | HeadsetControl (facts only), Solaar (facts only) |
| **Razer** | Viper V2/V3 Pro, DeathAdder V3 Pro/HyperSpeed, Basilisk V3 Pro/X HyperSpeed, Orochi V2, Naga V2 Pro, Cobra Pro, HyperSpeed dongles… (90-byte report) | `1532:*` | 🧪 | openrazer (facts only) |
| **SteelSeries** | Aerox 3 / 5 / 9 Wireless, Prime (Mini) Wireless | `1038:1838`, `183A`, `1878`, `187A`, `1852`, `1854`, `185C`, `185E`, `1860`, `1862`, `1858`, `185A`, `1874`, `1876`, `1840`, `1842`, `1848`, `184A` | 🧪 | rivalcfg, HaloBattery |
| SteelSeries | Rival 3 Wireless (Gen 1 and 2), Rival 650 Wireless | `1038:1830`, `1872`, `1726`, `172B` | 🧪 | rivalcfg |
| **HyperX** | Pulsefire Haste Wireless (receiver / wired) | `03F0:028E`, `03F0:048E` | 🧪 | haste-control |
| HyperX | Pulsefire Haste 2 Wireless, Haste 2 Mini, Haste 2 Core Wireless, Pulsefire Saga Pro | `03F0:0D97`, `0F98`, `0DA0`, `0AB5`, `06BF` | 🧪 | HaloBattery, ngenuity-linux-cli |
| HyperX | Pulsefire Dart (receiver) | `0951:16E1` | 🧪 | hyperx_pulsefire_dart_reverse_engineering |
| HyperX | **Cloud Flight Wireless** headset | `0951:1723` | ✅ | verified by [@Perrogamer777](https://github.com/Perrogamer777) |
| HyperX | Cloud Flight Wireless headset (other PID) | `0951:16C4` | 🧪 | HyperHeadset, hyperx-cloud-flight, hyperx-cloud-flight-wireless, HeadsetControl (facts only) |
| HyperX | Cloud II Wireless headset (HP version) | `03F0:0696`, `03F0:018B` | 🧪 | HyperHeadset, HeadsetControl (facts only) |
| HyperX | Cloud Alpha Wireless headset | `03F0:098D` | 🧪 | HyperHeadset, HeadsetControl (facts only) |
| HyperX | Cloud III S Wireless headset | `03F0:02CC` | 🧪 | HyperHeadset, HeadsetControl (facts only) |
| **Glorious** | Model O, O-, D and D- Wireless (receiver and wired) | `258A:2022`, `2024`, `2023`, `2025`, `2011`, `2013`, `2012`, `2014` | 🧪 | HaloBattery, mxw |
| Glorious | Series 2: Model O 2 Wireless, Model O PRO Wireless, Model D 2 PRO | `258A:2033`, `2027`, `2034`, `2036`, `201A` | 🧪 | GloriousBatteryMonitor-Go, Wireless-Device-Battery-Monitor (facts only) |
| **WLmouse** | Beast X, Beast X Max, Beast X Mini Pro | `36A7:A887`, `A880`, `A881`, `A868` | 🧪 | mouse-battery-tray via HaloBattery |
| **G-Wolves** | Shared 8K receiver; HTS Plus, Lycan, HTXU, Fenrir Pro/Asym, HTX Mini, WARG, HTM Plus, HSK Pro 2.0 | `33E4:3854` and each model's PIDs | 🧪 | mouse.xyz via HaloBattery |
| **Endgame Gear** | XM2we | `3367:1961` | 🧪 | xm2we-linux via HaloBattery |
| **DAREU** | A950 (Compx receiver) | `260D:1074`, `1084` | 🧪 | MousePower via HaloBattery |
| **Fantech** / Redragon | Helios Go XD5 (wired / receiver), Redragon Invader Pro | `25A7:FA7B`, `FA7C`, `FA7E` | 🧪 | xd5-go-web via HaloBattery |
| **VAXEE** | XE-S, E1 and other wireless models (VXD receivers) | `3057:*` (page `FF05`) | 🧪 | VAXEE web driver via HaloBattery |
| **ZOWIE** | EC-CW (receiver / wired), U2, DW series | `04A5:8006`, `8005`, `8008`, `800A` | 🧪 | zowie-battery-tray via HaloBattery |
| **Finalmouse** | UltralightX (dongle) | `361D:0100` | 🧪 | XPanel via HaloBattery |
| **Keychron** | M5, Ultra-Link 8K and Link-KM receivers | `3434:D048`, `D028`, `D026` | 🧪 | keychron-battery-dkms via HaloBattery |
| **Pulsar** | X2 V2 / X2H / Xlite V3, X2 CrazyLight, X2N CrazyLight, TenZ, 8K Dongle Gen.2 / 8K Link (the model behind the receiver is read from the mouse: ~40 XS-1 models) | `3710:5406`, `5501`, `5504`, `3414`, `3415`, `3510`, `3554:F507`, `F508`, `F509` | 🧪 | vxe-mouse-battery, HaloBattery |
| Pulsar | X2 V3 Mini (SONiX, 8K receiver / wired) | `3710:5403`, `3402` | 🧪 | pulsar-x3-python via HaloBattery |
| **VXE / ATK** | VXE R1 Pro / Pro Max / SE+, VXE MAD R, ATK X1 Pro / Ultimate, ATK Fire X 8K, A9 Ultimate / SE / Air+, Dragonfly A9 NB Ultra, U2 Ultra | `3554:F58A`, `F58C`, `F58E`, `F58F`, `373B:1272`, `1273`, `1085`, `104D`, `1040`, `103F`, `101A`, `1286`, `101B`, `1278`, `111A`, `11B6`, `11D9`, `10C9`, `1279`, `11F4` | 🧪 | vxe-mouse-battery, HaloBattery, Wireless-Device-Battery-Monitor (facts only) |
| **LAMZU** | Atlantis V2, Atlantis / Thorn (4K) (Compx receiver) | `3554:F50D`, `F50F`, `F510` | 🧪 | HaloBattery |
| LAMZU | Maya X (8K dongle / wired) | `373E:001E`, `001C` | 🧪 | HaloBattery |
| **VGN** | Dragonfly 4K, F1 / F1 SE, F2 Pro Max / Ultra+ / Master, Y2 Ultra / Master / Pro Max, UFO Pro / Ultra | `3554:F505`, `F506`, `F503`, `FB50`, `F50B`, `FB3E`, `FB49`, `FB4A`, `FB4B`, `FB52`, `FB54`, `FB56`, `FB58` | 🧪 | HaloBattery, Wireless-Device-Battery-Monitor (facts only) |
| VGN | Dragonfly F2 MasterGT / Turbo / Turbo+, 3 Mini SE+, 3 MasterGT, Y2 V2 MasterGT, F1 V2 SE+ | `391D:102D`, `1039`, `1A05`, `1A1A`, `1A2F`, `1A30`, `1A31`, `1A32` | 🧪 | Wireless-Device-Battery-Monitor (facts only) |
| VGN | Dragonfly 3 Pro (AJ139 protocol) | `391D:1A03` | 🧪 | Wireless-Device-Battery-Monitor (facts only) |
| **Zaopin** | Z2 4K, Z2 (1K) | `3554:F527`, `F526`, `F524` | 🧪 | HaloBattery |
| **Teevolution** | Terra Pro | `3554:F523`, `F520` | 🧪 | HaloBattery |
| **HATOR** | Quasar 3 PRO / Ultra / Ultima / 3WL / 3UL, Pulsar 3 Ultra / PRO | `379A:3328`, `0CEC`, `3319`, `0CF0`, `3308`, `3901`, `3904` | 🧪 | Wireless-Device-Battery-Monitor (facts only) |
| **Redragon** | M991 / K1NG Max, M916 Pro / M913 (Compx receiver) | `3554:F5D5`, `F55D`, `F55E` | 🧪 | HaloBattery |
| **Corsair** | Sabre v2 Pro Ultralight / MG (Compx receiver) | `1B1C:2B2A`, `2B34` | 🧪 | HaloBattery, Wireless-Device-Battery-Monitor (facts only) |
| **Hitscan** | Hyperlight (8K receiver, 2.4 GHz and wired; X and N wired) | `3770:0300`, `0200`, `0100`, `0136`, `0194` | 🧪 | HaloBattery, Wireless-Device-Battery-Monitor (facts only) |
| Other Compx brands | Scyrox V6 / V8, Cougar Revenger Pro (4K), Kysona M600, Pwnage Symm 3, CHERRY XTRFY, ENDORFY LIV (Plus), HECATE (wired), Dark Project, GravaStar Mercury, Kreo Anzu, Lofree Hypace, Ardor Gaming, Force One, IO Aurora, Red Square Kiro, DELUX, Akko, MpandaMouse, Monka | `3554:F5F7`, `F5F6`, `F5DF`, `F5DE`, `F5DC`, `F57C`, `F57D`, `3662:2012`, `046A:0330`, `3299:00A7`, `3738:00B0`, `35BB:D3FA`, `D3FC`, `D3FD` and other `3554:*` | 🧪 | Wireless-Device-Battery-Monitor (facts only), HaloBattery |
| Other Compx receivers | Any `3554` / `373B` / `3710` / `391D` / `379A` mouse with the 16–17-byte `FF02:0002` collection (AULA keyboards / `3554:FA09` are excluded) | `3554:*`, `373B:*`, `3710:*`, `391D:*`, `379A:*` | 🧪 generic | vxe-mouse-battery |
| **Ninjutso** | Sora V3, Ten / Ten Air | `093A:EB02`, `E010`, `EB01`, `E020` | 🧪 | HaloBattery, ninjutso-battery-tray |
| Ninjutso | Sora V2; **Sprime** PM1 (same protocol) | `1915:AE1C`, `AE11`; `1915:AC1C`, `AD8C`, `AC11`, `AC12`, `AC13` | 🧪 | NinjaForce web app, Sora_tray, Wireless-Device-Battery-Monitor (facts only) |
| **Darmoshark** | N5, M3 PRO and others with the "1K NRF Receiver" | `1915:0723`, `0725`, `0734`; wired `073C`, `072D` | 🧪 | darmoshark-battery, Wireless-Device-Battery-Monitor (facts only) |
| **ASUS** | ROG Gladius III (Wireless / Aimpoint / Eva 2), Chakram (X), Harpe Ace Aim Lab, Keris Wireless (Aimpoint / EVA), Spatha X, Pugio II, Strix Impact II Wireless, TUF M4 Wireless, TX Gaming Mouse (Mini) | `0B05:1A72`, `1A70`, `1B0C`, `1B0A`, `197F`, `197D`, `1A1A`, `1A18`, `1A94`, `1A92`, `1A68`, `1A66`, `1979`, `1977`, `19F4`, `1A8D`, `1AF5`, `1AF3`, `1C5A`, `1C57`, `1C56`, `18E5`, `18E3`, `1960`, `195E`, `1A59`, `1A57`, `1908`, `1906`, `1949`, `1947` | 🧪 | G-Helper (facts only) via HaloBattery |
| **Cooler Master** | MM712, MM731 (shared receiver / wired) | `2516:01B7`, `0169`, `0167` | 🧪 | coolermaster-usb-protocol, MM731-Controller via HaloBattery |
| **CHERRY** | MX 3.0S Wireless (receiver / wired) | `046A:00EA`, `00E3` | 🧪 | BatteryWatch via HaloBattery |
| **Machenike** | L7 Arctic / L7 Mix (receiver / wired) | `248A:FF4C`, `FF4E` | 🧪 | official L7 Mix app via HaloBattery |
| **MSI** | VERSA PRO Wireless, VERSA 300 Elite Wireless, Clutch GM31 Lightweight Wireless | `0DB0:1FC6`, `9E22`, `0D3C`, `0D3B` | 🧪 | HaloBattery |
| **Bluetooth** | Mice **and keyboards** the system already recognizes: Magic Mouse/Keyboard, Keychron, MX Keys, NuPhy, Lofree… (macOS `BatteryPercent`, Windows `DEVPKEY_Bluetooth_Battery`) | — | ✅ native macOS mechanism · 🧪 Windows | — |
| **Standard HID battery** | Any mouse or keyboard that reports Battery Strength (`0x06:0x20`) or Battery System (`0x85`) | any | 🧪 generic, read-only (`GET_REPORT` only) | USB HID Usage Tables |
| Keychron | **Link** receiver (keyboards) — recognized, battery not supported yet: [help in #2](https://github.com/Wachitugo/cheddar/issues/2) | `3434:D031` | 🔜 | — |
| Corsair | Dark Core RGB Pro SE, M65 RGB Ultra Wireless, M75 Wireless ("bragi" protocol) | `1B1C:1B7F`, `1BA6`, `1BB5`, `1BDC` | 🔜 | ckb-next / OpenLinkHub via HaloBattery |
| **MCHOSE** | L7 / M7 / A7 / K7 (inverted bytes), G7 | `5253:*`, `A8A5:2255` | 🔜 | mchose-linux via HaloBattery |
| **Rapoo** | VT7, VT9 Pro (passive reports) | `24AE:1413`, `4613`, `185A` | 🔜 | RAPOO HUB via HaloBattery |
| **G-Wolves** (old protocol) | VUK, HT-S2, Fenrir Max, HTS Ultra, HTR, HSK Pro/Plus/Lite, ACE… | `33E4:*` | 🔜 | mouse.xyz via HaloBattery |
| Darmoshark (Telink chip `248A:FF**`), Darmoshark / Orbital Pathfinder V1 (`1915:0746`, `0747`), LAMZU Tachi (`37B0:000C`), Roccat / Turtle Beach | — | — | 🔜 | documented protocols exist; tests and confirmed PIDs are missing |
| AJAZZ AJ139P V3 MAX (`A8A5:2266`), HyperX Pulsefire Haste 2 Pro 4K, MSI Clutch GM41 (`0DB0:0D4C`, `0D4B`, passive reports), ASUS ROG OMNI / Harpe II, Mad Catz, Sharkoon, Marvo, Vaxee by PID | — | — | 🔜 | request not confirmed on hardware or no public protocol |

¹ The `3151:402D` receiver is also used by the **AJ179 Pro** and the **Attack Shark R3**. Cheddar tells them apart by the product name: "AJAZZ 2.4G 8K" is shown as AJ159 Pro and "2.4G Wireless Mouse" as Attack Shark R3. The exact model (AJ159 Pro vs AJ179 Pro) can only be read with an ID query the mouse answers while awake; it isn't implemented yet.

² Only the `FFFF:0002` collection of mouse receivers is queried; known keyboard receivers are excluded.

> [!NOTE]
> Experimental drivers are on by default. If one gives you trouble, you can turn them off in **Preferences → Devices**.

### Keyboards

Cheddar shows keyboards next to mice (since 1.4.0), with a keyboard icon and a **Keyboards** group in **Devices**. It reads:

- **Bluetooth keyboards**: the battery macOS or Windows already knows (the one in the Bluetooth menu), without sending anything to the keyboard.
- **Keyboards with the standard HID battery** (Battery Strength / Battery System), only with `GET_REPORT`.
- **Keychron 2.4 GHz** (Link receiver `3434:D031`): recognized, but its battery uses Keychron's own protocol and isn't supported yet. If you have one, share `Cheddar --list --verbose` in [#2](https://github.com/Wachitugo/cheddar/issues/2).

Each device can have its own low battery threshold (*Configure… → Battery* on macOS, *Device configuration → Low battery alert per device* on Windows). Cheddar never changes a keyboard's settings.

### Headsets

Cheddar shows wireless headsets next to mice and keyboards (macOS only for now), with a headphones icon and a **Headsets** group in **Devices**. Like keyboards, they're **read-only**: Cheddar only asks for the battery and the charging state and never changes their settings, so **Configure…** only has the **Battery** tab (with the headset's own low battery threshold).

- **HyperX Cloud II, Cloud Alpha and Cloud III S Wireless** (🧪): the headset reports its percentage and whether it's charging.
- **HyperX Cloud Flight Wireless**: the headset reports its battery **voltage**, which Cheddar converts to a percentage. It doesn't say whether it's charging, so Cheddar detects it from the voltage, 5–10 s after you plug in the cable. While it charges the voltage is the charger's and doesn't tell the level, so the level shown is the **last one read before charging** (or `--` if there's none yet).
- **Logitech G733, G933, G935, G533, G PRO, PRO X and PRO X 2** (🧪, USB dongle): the headset reports its battery voltage and whether it's charging over HID++; Cheddar converts the voltage to a percentage with a curve for each model family.

### Help verify your mouse

Do you have one of the 🧪 mice? Run `--print` (see [Command line](#command-line)) and open a [device issue](https://github.com/Wachitugo/cheddar/issues/new?template=new_device.yml) with the result. If the reading matches the official software, the driver becomes ✅.

## Platforms

| Platform | Status | Download | Notes |
|---|---|---|---|
| **macOS 13+** (Apple Silicon and Intel) | ✅ Stable | [`Cheddar.dmg`](https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar.dmg) | Menu bar and main window, software settings, Measure DPI/polling |
| **Windows 10/11** (x64 and ARM64) | 🧪 Beta, not tested on hardware | [`Cheddar-Setup.exe`](https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-Setup.exe) (installer) · [portable `.zip`](https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-Windows.zip) | System tray, same drivers, Measure DPI/polling, [details](windows/README.md) |

## Windows (beta)

Cheddar also has a **Windows** version: an app with its own window and a system tray icon with your mice's battery, the **same drivers** as macOS (read-only), low battery alerts, Measure DPI and polling rate with Raw Input, start with Windows, update notices, the same four languages and a command-line mode (`Cheddar.exe --print | more`, `--list`).

<p align="center"><img src="docs/images/windows-main.png" width="720" alt="Cheddar for Windows: the Devices section with one card per mouse"></p>

The window has a sidebar with **Devices** (one card per mouse with its battery, a level bar that turns red when it's low, charging state and last reading), **Tools** (Measure DPI and polling rate), **Device configuration** (hardware settings and how to help enable them), **Preferences** and **About**. It follows the Windows light/dark theme and remembers its size and position. Closing it keeps Cheddar in the tray (click the icon to reopen it) or exits, as you prefer; when Cheddar starts with Windows it stays in the tray.

**Always in sight:** the battery shows on Cheddar's taskbar button (colored bar + badge) and in the tray icon. If Windows hides the icon behind **^**, Cheddar shows how to pin it. There's also an experimental widget drawn on the taskbar (Preferences → Taskbar).

<p align="center"><img src="docs/images/windows-taskbar.png" width="720" alt="The experimental battery widget next to the notification area, the same size as the taskbar clock"></p>

1. Download the installer: [`Cheddar-Setup.exe`](https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-Setup.exe) (x64) or [`Cheddar-Setup-arm64.exe`](https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-Setup-arm64.exe) (Windows on ARM).
2. Open it. If **"Windows protected your PC"** (SmartScreen) appears, click **More info → Run anyway**: Cheddar doesn't have a paid Microsoft signature yet.
3. Follow the wizard (English, Español, Português or 简体中文). It installs **only for your user, without administrator rights**, in `%LOCALAPPDATA%\Programs\Cheddar`, adds Cheddar to the **Start menu** and, if you want, a desktop shortcut and **start with Windows**.
4. Cheddar opens its window when the installer finishes. Later, open it from the **Start menu**; its icon also stays next to the clock (or under the **^** arrow).

To update, run the new installer: it closes Cheddar and replaces it, keeping your preferences. To uninstall: **Settings → Apps → Installed apps → Cheddar → Uninstall**.

**Portable version:** if you prefer not to install anything, download [`Cheddar-Windows.zip`](https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-Windows.zip) ([ARM64](https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-Windows-arm64.zip)), unzip it and open `Cheddar.exe`. It's a single self-contained `.exe`: it doesn't install .NET or drivers.

> ⚠️ **Beta, not tested on hardware:** it builds and passes its tests on GitHub Actions, but it hasn't run with real mice yet. If you have Windows, follow the [tester guide](docs/WINDOWS-BETA-TESTING.md) (10 min) and tell us how it went. The guide also explains how to **capture the protocol** of your mouse's official software with Wireshark + USBPcap so Cheddar can learn to configure it.

More technical information: [windows/README.md](windows/README.md).

## Installation

### Requirements

- macOS 13 Ventura or later
- Mac with Apple Silicon or Intel

### Install the app (recommended)

1. **Download [Cheddar.dmg](https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar.dmg)**: it's always the latest version.
2. Open it and **drag Cheddar to the Applications folder**.
3. **The first time**, macOS will block it because Cheddar isn't notarized by Apple (it's a free project without a paid Developer ID). To open it, choose one of these options:
   - **Right-click** (or Control-click) Cheddar in Applications → **Open** → **Open**.
   - Or go to **System Settings → Privacy & Security** and click **Open Anyway** next to the Cheddar notice.
   - Or, in Terminal:

     ```sh
     xattr -dr com.apple.quarantine /Applications/Cheddar.app
     ```

The mouse icon then appears in the menu bar. To open it automatically, turn on **Preferences → Open at login**.

> [!TIP]
> Prefer a zip? Download [Cheddar-macOS.zip](https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-macOS.zip), unzip it and move the app to Applications. The first-launch steps are the same.

### For developers: build from source

You need the Xcode Command Line Tools (`xcode-select --install`). Full Xcode isn't required.

```sh
git clone https://github.com/Wachitugo/cheddar.git
cd cheddar
make install      # builds, copies to /Applications and opens it
```

| Command | What it does |
|---|---|
| `make build` | Builds `build/Cheddar.app` (universal) |
| `make run` | Builds and opens the app |
| `make test` | Runs the driver tests and the localization check |
| `make install` / `make uninstall` | Installs to `/Applications` or removes it along with its preferences |
| `make dmg` | Creates `dist/Cheddar.dmg` (with background and Applications shortcut) |
| `make dist` | Creates `dist/Cheddar-macOS.zip` |
| `make release` | Creates both, with the stable names the download links use |
| `make icon` / `make previews` | Regenerates the icon and the README images |

## Usage

Open the app: the [main window](#main-window) opens, Cheddar appears in the Dock, and a mouse with the percentage appears in the menu bar. Clicking the menu bar icon opens a compact menu with:

- **One card per mouse**, with its level, whether it's charging and when it was read. The **Configure…** link opens the mouse's configuration in the main window.
- **Open Cheddar** (⌘O).
- **Refresh now** (⌘R).
- **Measure DPI…** (⌘D) and **Preferences…** (⌘,), which open those sections of the main window.
- **Check for Updates…**
- **Quit Cheddar** (⌥⌘Q), the only way to really quit (see below).

The battery is read when the app opens, when you open the menu, when the Mac wakes up and at the interval you choose.

## Main window

<p align="center"><img src="docs/images/mac-main.png" width="720" alt="Cheddar's main window on macOS: the Devices section with one card per mouse"></p>

Since 1.3.0 Cheddar on macOS also has a window, like the Windows version. Its sidebar has:

- **Devices**: one large card per mouse with its battery, a level bar (orange when it's getting low, red below the threshold), charging state, last reading, **Verified** or **Experimental** status and a **Configure…** button.
- **Tools**: [Measure DPI](#measure-dpi) and polling rate.
- **Device configuration**: the [software settings](#software-settings) and the [hardware settings](#hardware-mouse-settings-in-development) of each mouse.
- **Preferences** and **About** (version, updates, Ko-fi and community testers).

The window remembers its size and position and follows the light/dark appearance. **Closing it never quits Cheddar**: it keeps reading the battery from the menu bar. Also **⌘Q** (and **Quit** in the Dock) only closes the window and keeps Cheddar in the menu bar (by default it also leaves the Dock); the first time, a bubble under the menu bar icon reminds you. To quit for real, use **Quit Cheddar** in the menu bar menu. Logging out, restarting or shutting down, and installers, still quit Cheddar normally. Prefer the classic behavior? Turn off **⌘Q keeps Cheddar in the menu bar** in *Preferences → General*.

**Dock icon** (*Preferences → General → Dock*):

| Option | Behavior |
|---|---|
| **Only while the window is open** (default) | The icon appears when you open the window and disappears when you close it (or press ⌘Q); Cheddar keeps running in the menu bar. |
| **Always** | Cheddar stays in the Dock even with the window closed. Click the icon to open the window; right-click it to see the primary mouse's battery, **Open Cheddar** and **Refresh now**. |
| **Never** | Menu bar only, like Cheddar 1.2. Open the window from the menu (⌘O). |

With **Show low battery on the Dock icon** (on by default), the Dock icon shows a badge with the primary mouse's percentage when it's at or below the low battery threshold and not charging.

macOS only keeps an app's icon in the Dock after it quits if the app is pinned. Click **Keep in Dock** in *Preferences → General → Dock* (shown when the Dock icon is set to **Always**) to pin Cheddar, or **Remove from Dock** to unpin it. The Dock reloads for a second; Cheddar never changes the Dock on its own.

When Cheddar starts at login (or with `--background`) it doesn't open the window: it appears in the menu bar (and in the Dock, if set to **Always**). Opening Cheddar again from Finder or Spotlight brings the window to the front.

<details><summary>Dark mode</summary>

<p align="center"><img src="docs/images/mac-main-dark.png" width="720" alt="Cheddar's main window in dark mode"></p>
</details>

## Launch animation

<p align="center"><img src="docs/images/splash.gif" alt="Cheddar launch animation" width="320"></p>

When you open Cheddar (macOS and Windows), the icon fills with cheese while the first battery reading finishes (1–2 s). A click or <kbd>Esc</kbd> skips it, it isn't shown when Cheddar starts with the system, it respects **Reduce motion**, and you can turn it off in **Preferences → General**.

## Preferences

| Section | Option |
|---|---|
| **Devices** | List of detected mice (brand, VID:PID, driver, status), the mouse shown in the menu bar (automatic = the one with the lowest battery) and whether experimental drivers are on |
| **General** | Open at login, launch animation, refresh interval (30 s, 1, 2 or 5 min) and [language](#languages) |
| **Dock** | [Dock icon](#main-window): only while the window is open (default), always, or never; and show low battery on the Dock icon |
| **Menu bar** | Icon style (mouse with level, system symbol or text only) and show or hide the percentage |
| **Low battery** | Threshold (5–50 %) and notification. Red is used below the threshold and orange below twice the threshold |
| **Updates** | Check for updates automatically (on by default), date of the last check and a *Check now* button |

## Languages

Cheddar is available in **English**, **Español**, **Português (Brasil)** and **简体中文**. By default it follows your system language (falling back to English). To choose another one, go to **Preferences → General → Language** and click **Restart Cheddar**. The Windows beta has the same option in its Preferences.

The command-line mode (`--print`, `--list`…) is always in English, so the output pasted into issues looks the same for everyone. Want to add or improve a translation? See [CONTRIBUTING.md](CONTRIBUTING.md#translations).

## Updates

Cheddar checks for a new version **when it opens and once a day** (also when the Mac wakes up, if 24 h have passed). When there is one:

- **🎉 Update available: vX.Y.Z** appears at the top of the menu, and a dot appears on the menu bar icon.
- Clicking it opens a window with the release notes and the **Download** (gets the `.dmg`), **Later** and **Skip this version** buttons.
- If notifications are allowed, you get **a single notice** per version.

To install it, open the downloaded `.dmg` and drag Cheddar to Applications, replacing the previous version. You can also check manually with **Check for Updates…** in the menu.

> 🔒 **Privacy:** this is Cheddar's only internet connection. It only queries `https://api.github.com/repos/Wachitugo/cheddar/releases/latest`, without cookies or identifiers, and never sends data about you or your mouse. You can turn it off in *Preferences → Updates → Check for updates automatically*.

> 👀 Prefer to hear about it on GitHub? Click **Watch → Custom → Releases** on the repository.

## Measure DPI

Your mouse has no software for Mac and you don't know which DPI it's on? Open **Measure DPI…** from the menu (⌘D) or from **Configure… → Performance**:

1. Choose the mouse (or "All mice") and the distance: 5, 10 or 15 cm, or 2, 4 or 6 inches.
2. Place a ruler next to the mouse, press **Start** and slide it in a straight line for that distance.
3. Press **Finish** (or Return / Space). Cheddar shows the DPI rounded to steps of 50 and the exact value.

Take **3 measurements**: Cheddar shows the average and warns you if they differ by more than 5 %.

**How it works.** Cheddar adds up the raw counts the sensor sends (the X/Y axes of the HID report) and divides them by the inches travelled. These counts don't go through macOS pointer acceleration, so the result is the mouse's real DPI. The tool **only measures: it doesn't change the DPI**. Mice with *angle snapping* or *motion sync* can vary by ±3 %.

**Permission.** To read that raw movement, macOS requires the **Input Monitoring** permission (*System Settings → Privacy & Security → Input Monitoring*). Cheddar only asks for it when you use the tool, opens the mouse only while measuring, doesn't "capture" it (the pointer keeps moving normally) and never reads the keyboard or stores anything except the last DPI measured for each mouse.

## Command line

```sh
APP=/Applications/Cheddar.app/Contents/MacOS/Cheddar

$APP --print   # reads the battery of every supported mouse
# [Verified] AJAZZ AJ159 Pro (AJAZZ / Attack Shark, 3151:402D): 100%

$APP --list    # lists every HID collection (to report new mice)
# VID:PID    Page:Usage  Transport   Driver                 Product · Interface collections
# 3151:402D  FFFF:0002   USB         ajazz-sonix-8k         AJAZZ 2.4G 8K · Collections: FFFF:0002, …

$APP --list --verbose   # also prints each interface's report descriptor in hex

$APP --measure-dpi 10   # measures DPI by moving the mouse 10 cm (Enter to start and finish)
# DPI ≈ 800 (exact: 803)

$APP --check-updates   # shows the local version, the latest release and whether there's an update
```

The command-line output is always in English (see [Languages](#languages)).

> [!NOTE]
> `--measure-dpi` needs your terminal app (Terminal, iTerm…) to have the *Input Monitoring* permission.

## Software settings

Since most manufacturers have no Mac software, Cheddar includes **settings that work with any mouse** because they're applied by macOS, without the manufacturer's protocol. They're in **Preferences → Mouse** and in the **Cheddar settings** tab of **Configure…**. They apply while Cheddar is open, and **Restore system defaults** puts everything back as it was.

| Setting | What it does | Permission |
|---|---|---|
| 📏 **Measure DPI** | The sensor's real DPI with a ruler ([details](#measure-dpi)) | Input Monitoring |
| 📈 **Measure polling rate** | Reports per second while you move the mouse in circles for 3 s (average, peak and nearest standard rate) | Input Monitoring |
| 🎯 **Turn off acceleration** | 1:1 movement, great for games | — |
| 🎚️ **Acceleration and sensitivity** | macOS acceleration curve (0–3) and sensitivity multiplier (×0.25 – ×4) | — |
| 🖱️ **Buttons** | Button 3 (wheel), 4 and 5 (side) → Back, Forward, Mission Control, Show Desktop, Launchpad, Switch app, a custom keyboard shortcut or Disabled. By default 4 = Back and 5 = Forward | Accessibility |
| 🔃 **Scroll** | Reverse the direction **on the mouse only** (the trackpad doesn't change), speed (×0.5 – ×5) and linear scrolling of N lines without smoothing or acceleration | Accessibility |

**Why each permission:**

- **Input Monitoring:** used by the measurements to read the sensor's raw counts. It's only requested when measuring, and the mouse is only opened during the measurement.
- **Accessibility:** macOS requires it to modify clicks and scrolling (a `CGEventTap`). Cheddar only intercepts the extra buttons and the wheel, never the keyboard. If you remove the permission, the tap turns itself off and the mouse goes back to normal.
- Acceleration and sensitivity don't need permissions: they use `IOHIDServiceClientSetProperty`, the public IOKit API macOS uses to apply its own mouse speed preference.

> [!NOTE]
> Buttons and scrolling apply to **every mouse**: macOS doesn't reliably report which mouse sent each click. Scrolling tells the wheel (discrete events) apart from the trackpad and Magic Mouse (continuous events). Sensitivity changes the resolution macOS assumes for the mouse; if it has no effect on your model, change the mouse's DPI.

## Hardware mouse settings (in development)

Settings stored **in the mouse's memory** need the manufacturer's protocol:

| | Software (any mouse) | Hardware (per model) |
|---|:--:|:--:|
| Pointer acceleration and sensitivity | ✅ | — |
| Extra buttons and shortcuts | ✅ (while Cheddar is open) | 🔜 in the mouse's memory |
| Scrolling (reverse, speed, linear) | ✅ | — |
| Measure DPI and polling rate | ✅ | — |
| DPI stages, polling rate | — | 🔜 |
| LOD, debounce, angle snapping, ripple, motion sync | — | 🔜 |
| Sleep timer, RGB, profiles | — | 🔜 |

> [!WARNING]
> **No model has hardware configuration enabled yet.** In **Configure…**, each setting says *"Requires the manufacturer's protocol"* and whether there's a *documented protocol, unverified* for that model or none. Next to DPI and polling rate you see the measured value and a **Measure** button.

Why? The **AJ159 Pro with the `3151:402D` receiver doesn't answer the configuration protocol documented** for other AJAZZ models (it only answers the battery query). Sending unverified commands could leave the mouse misconfigured. Enabling it needs a **capture of the official software** making each change. See how in [Capture a protocol](CONTRIBUTING.md#capture-a-protocol).

## How it works

1. An `IOHIDManager` enumerates HID devices **without opening them**, which is why the *Input Monitoring* permission isn't needed, and reports when they're connected or disconnected.
2. Each collection is matched against the registered drivers (`DriverRegistry`), checking every usage pair of the interface, not only the primary one. The first driver that recognizes it takes over, and collections of the same receiver are grouped so the mouse isn't duplicated.
3. The driver opens **only** the collection it needs (usually a *vendor* interface) and sends a **status query**: a feature report, an output report with a response, or passive listening to the reports the receiver already sends.
4. Readings run on a background queue with short timeouts, so a sleeping mouse never blocks the app.

[docs/PROTOCOL.md](docs/PROTOCOL.md) describes the protocol of each receiver family, with real frame examples.

## Troubleshooting

<details>
<summary><b>The menu bar shows <code>--</code></b></summary>

- Check that the receiver is connected and the mouse is on. Move the mouse to wake it up and click **Refresh now**.
- Run `--list`. If your receiver shows up without a driver (`-`), your mouse isn't supported yet: [report it](https://github.com/Wachitugo/cheddar/issues/new?template=new_device.yml).
- If it's a 🧪 driver, make sure **Use experimental drivers** is on.
</details>

<details>
<summary><b>The number looks dimmed</b></summary>

The mouse is asleep or off and the app shows the last reading it knows. It goes back to normal as soon as the mouse answers.
</details>

<details>
<summary><b>macOS says the app "can't be opened" or "is damaged"</b></summary>

That's Gatekeeper, because the app isn't notarized by Apple. Run `xattr -dr com.apple.quarantine /Applications/Cheddar.app` or open it with right-click → **Open**.
</details>

<details>
<summary><b>The "Allow" button does nothing / I lost the permissions after updating</b></summary>

macOS shows a permission prompt **only once**. If you already answered it, or if the app's signature changed (this happens when updating a version signed *ad-hoc*), the button shows nothing. Cheddar then opens **System Settings** and shows you the steps:

1. Go to **System Settings → Privacy & Security → Input Monitoring** (for Measure DPI/polling) or **Accessibility** (for buttons and scrolling).
2. Turn on **Cheddar** in the list. If it isn't there, click **+** and choose `Cheddar.app` in Applications (the notice's **Show Cheddar in Finder** button puts it right at hand to drag it in).
3. If it was already on, **remove it with −** and add it again: the old entry belongs to the previous version.
4. If macOS asks for it, click **Restart Cheddar**.

If turning it off and on doesn't help (common after updating from 1.0 or 1.1), reset the permission from **Terminal** and try again:

```sh
tccutil reset ListenEvent io.github.wachitugo.cheddar     # Input Monitoring
tccutil reset Accessibility io.github.wachitugo.cheddar   # Accessibility
```

Then reopen Cheddar and click **Allow**: the macOS prompt appears again.

The notice updates by itself when you come back to the app. Releases signed with the stable certificate keep their permissions when updating (see [CONTRIBUTING](CONTRIBUTING.md#stable-signing-and-permissions)).
</details>

<details>
<summary><b>"Open at login" doesn't work</b></summary>

Move the app to `/Applications` before turning it on. If you move it afterwards, turn it off and on again. You can also check it in **System Settings → General → Login Items**.
</details>

<details>
<summary><b>The percentage doesn't match the official software</b></summary>

Some receivers report the charge in steps (of 10 % or 25 %) or freeze it while the mouse is charging. If the difference is large, open a [bug](https://github.com/Wachitugo/cheddar/issues/new?template=bug_report.yml) with the output of `--print`.
</details>

## Project structure

```
cheddar/
├── Sources/Cheddar/
│   ├── App.swift                  # entry point and command-line mode (--print, --list)
│   ├── AppDelegate.swift          # menu bar item, menu, timer and windows
│   ├── Core/
│   │   ├── DeviceManager.swift    # hot-plug detection and background readings
│   │   ├── Localization.swift     # L() helper and language selection
│   │   ├── Models.swift           # HIDDeviceInfo, DetectedMouse, BatteryReading…
│   │   ├── Settings.swift         # preferences (UserDefaults)
│   │   └── Notifier.swift         # low battery notifications
│   ├── Drivers/
│   │   ├── BatteryDriver.swift    # protocol + driver registry
│   │   ├── ConfigurableDriver.swift # architecture to configure mice (DPI, polling…)
│   │   ├── HIDChannel.swift       # synchronous HID I/O with timeouts
│   │   ├── RongyuanDriver.swift   AjazzCompxDriver.swift  AjazzXctechDriver.swift
│   │   ├── AttackSharkDriver.swift   LogitechHIDPPDriver.swift  RazerDriver.swift
│   │   └── GenericHIDBatteryDriver.swift
│   └── UI/                        # menu bar icon, cards, preferences and configuration
├── Tests/                         # parser, timeout and HID descriptor tests (make test)
├── Resources/                     # Info.plist, AppIcon.icns and <lang>.lproj translations
├── scripts/                       # build, signing, tests, localization and link checks, icons, previews, release notes
├── windows/                       # Windows beta (.NET 8): Core, tray app, CLI, tests and .resx translations
└── docs/                          # PROTOCOL.md, ADDING_A_DRIVER, WINDOWS-BETA-TESTING, release notes and images
```

## Roadmap

- [x] Multi-brand battery reading with hot-plug detection
- [x] Low battery alerts, preferences and login item
- [x] Configuration architecture (`ConfigurableDriver`, per-device window)
- [x] Update notices
- [x] Windows version (beta): system tray, same drivers, Measure DPI/polling
- [x] App and documentation in English, Español, Português and 简体中文
- [ ] Verify the 🧪 drivers on hardware (Attack Shark, Logitech, Razer and other AJAZZ variants)
- [ ] Charging state on the AJAZZ 2.4G 8K receiver (the candidate byte is identified but not confirmed)
- [ ] More brands: Corsair, MCHOSE, Rapoo, G-Wolves (old protocol)… ([contributions welcome](CONTRIBUTING.md))
- [ ] Verify the Windows beta on real hardware ([tester guide](docs/WINDOWS-BETA-TESTING.md))
- [ ] Battery history and discharge chart
- [ ] Signing and notarization with an Apple Developer ID
- [ ] **Mouse configuration** (DPI, polling rate, buttons, RGB, LOD…). It's **disabled on purpose**: writing unverified commands could leave the mouse misconfigured. Each capability will be enabled per model only once its protocol has been captured from the official driver and tested on real hardware.

## Contributing

Contributions are welcome, especially **new drivers**, **verifications** of the experimental ones and **translations**!

- Read the [contributing guide](CONTRIBUTING.md) and the [Code of Conduct](CODE_OF_CONDUCT.md).
- To add a brand, follow [docs/ADDING_A_DRIVER.md](docs/ADDING_A_DRIVER.md).
- To report a security issue, see [SECURITY.md](SECURITY.md).

## Community testers

Thanks to the people who tested Cheddar on their own hardware and turned a 🧪 driver into ✅:

| Tester | Device | Platform | Report |
|---|---|---|---|
| [@FCollante](https://github.com/FCollante) | Attack Shark X8 Plus (Xenta receiver `1D57:FA60`) | macOS | [#1](https://github.com/Wachitugo/cheddar/issues/1) |

Have a 🧪 mouse? [Help verify it](#help-verify-your-mouse) and your name goes here.

## Credits

Cheddar **reimplements** protocols that other projects documented publicly. **No code was copied** from any of them; only their descriptions of the message formats were used:

| Project | License | Contribution |
|---|---|---|
| [Aiacos/ajazz-control-center](https://github.com/Aiacos/ajazz-control-center) | GPL-3.0 | `0xF7` query of the AJAZZ "2.4G 8K" receivers |
| [Rafael-Ibarra-Beltran/aj159-battery-plasmoid](https://github.com/Rafael-Ibarra-Beltran/aj159-battery-plasmoid) | MIT | `0x0C` feature report of the AJAZZ Compx receivers |
| [Khabarovsk6000/Ajazz-AJ159P-Linux](https://github.com/Khabarovsk6000/Ajazz-AJ159P-Linux) | MIT | `0x10` query and `C0` frames of the XCTECH receiver |
| [Attack-Shark-Battery-KDE](https://gitlab.com/kxinha/Attack-Shark-Battery-KDE) and [daeoxide/attackshark-battery-windows](https://github.com/daeoxide/attackshark-battery-windows) | MIT | Attack Shark `03 MM 40 ST NN` passive frames |
| [Solaar](https://github.com/pwr-Solaar/Solaar) | GPL-2.0 | Reference (facts only) for the HID++ 2.0 battery features, HID++ 1.0 registers, Logitech receiver PIDs and the `0x1F20` ADC Measurement flags of the Logitech G headsets |
| [openrazer](https://github.com/openrazer/openrazer) | GPL-2.0 (driver) | Format (facts only) of Razer's 90-byte reports, PIDs and transaction IDs |
| [qu1ncky/BatteryTray](https://github.com/qu1ncky/BatteryTray) | MIT | List of Rongyuan receivers and the meaning of the `0xF7` query bytes |
| [krisgfx9/Wireless-Device-Battery-Monitor](https://github.com/krisgfx9/Wireless-Device-Battery-Monitor) | GPL-3.0 (facts only) | Model ID query of the Rongyuan receivers (AJ159 / AJ179) |
| [vamyane/MousePower](https://github.com/vamyane/MousePower) | MIT | DAREU variant (feature `0x08` → input `0x09`) |
| [qu1ncky/BatteryTray](https://github.com/qu1ncky/BatteryTray) | MIT | Xenta model table (X8 SE `02`, X8 Plus `06`, X8 Pro `08`…), wired PIDs and the `FF00:0001` collection of the `FA65` receiver |
| [MoFeng2223/BrimDeck](https://github.com/MoFeng2223/BrimDeck) | Apache-2.0 | `1D57:FA62` receiver and Attack Shark model table |
| [LaRataRene/rescue-whale](https://github.com/LaRataRene/rescue-whale) | MIT | Compx protocol of the Attack Shark X8 Ultra (`3554:FB43`/`FB44`) |
| [ferloom](https://github.com/ferloom/Wireless-Device-Battery-Monitor) and [krisgfx9](https://github.com/krisgfx9/Wireless-Device-Battery-Monitor) Wireless-Device-Battery-Monitor | GPL-3.0 (facts only) | Real X8 Pro and X8 SE frames used in the tests |
| [flozz/rivalcfg](https://github.com/flozz/rivalcfg) | WTFPL | SteelSeries `0x92`/`0xD2` and `AA 01` battery commands and their PIDs |
| [3F3Feng/trafficmonitor-mousemonitor](https://github.com/3F3Feng/trafficmonitor-mousemonitor) | MIT | `0xFFC0` collection and level decoding on SteelSeries |
| [okms/haste-control](https://github.com/okms/haste-control) | MIT | HyperX Pulsefire Haste Wireless protocol (`0x51` heartbeat), verified on macOS |
| [werquess/ajazz-aj139-macos](https://github.com/werquess/ajazz-aj139-macos) | MIT | AJAZZ AJ139 V2 MC protocol (`PROTOCOL.md`, `0x30` command) |
| [OpenMouse-Project/mouse-protocol](https://github.com/OpenMouse-Project/mouse-protocol) | AGPL-3.0 (facts only) | `0B 13` read of the AJAZZ AJ200 / AJ200P receivers |
| [ferloom/Wireless-Device-Battery-Monitor](https://github.com/ferloom/Wireless-Device-Battery-Monitor) | GPL-3.0 (facts only) | PIDs and names of Compx receivers (VGN, ATK, HATOR, Scyrox…), Darmoshark M3 PRO, Ninjutso Ten / Sora V2, AJ179 V2 MAX (checksum and link), Hitscan, HyperX |
| [mohammed-just/attack-shark-r6-cli](https://github.com/mohammed-just/attack-shark-r6-cli) | GPL-2.0 (facts only) | Sinowealth query of the Attack Shark R6 / R8 / R5 / M5 Ultra |
| [santeri3700/hyperx_pulsefire_dart_reverse_engineering](https://github.com/santeri3700/hyperx_pulsefire_dart_reverse_engineering) | CC0-1.0 | HyperX Pulsefire Dart battery query |
| [seerge/g-helper](https://github.com/seerge/g-helper) | GPL-3.0 (facts only) | `12 07` command of ASUS ROG / TUF mice |
| [HeyOkay/HaloBattery](https://github.com/HeyOkay/HaloBattery) | MIT | Protocol notes and hardware confirmations: HyperX Haste 2, Glorious, LAMZU, Pulsar/VXE/ATK/VGN/Zaopin/Teevolution, Ninjutso Sora V3, Darmoshark, SteelSeries, WLmouse, G-Wolves, Endgame Gear, DAREU, Fantech, VAXEE, ZOWIE, Finalmouse, Keychron, Logitech receivers, Pulsar model table (customer id 87), Pulsar X2 V3, Attack Shark R5/R6/R8/M5 Ultra, ASUS, Cooler Master, CHERRY, Machenike and MSI (each provider cites its original source) |
| [sizzlins/vxe-mouse-battery](https://github.com/sizzlins/vxe-mouse-battery) | MIT | 16-byte Compx packet (report `0x08`) and its checksum, verified on the VXE R1 PRO |
| [Ryu-CZ/hid-glorious-battery](https://github.com/Ryu-CZ/hid-glorious-battery) and [korkje/mxw](https://github.com/korkje/mxw) | GPL-2.0 / — | Glorious (Sinowealth) `00 00 02 02 00 83` query |
| [ayasaki-exs/darmoshark-battery](https://github.com/ayasaki-exs/darmoshark-battery) | GPL-2.0 | Darmoshark (Nordic) power query and response formats |
| [LennardKittner/HyperHeadset](https://github.com/LennardKittner/HyperHeadset) | MIT | Battery and charging queries of the HyperX Cloud Flight, Cloud II, Cloud Alpha and Cloud III S Wireless headsets, and the Cloud Flight voltage table |
| [kondinskis/hyperx-cloud-flight](https://github.com/kondinskis/hyperx-cloud-flight) and [srn/hyperx-cloud-flight-wireless](https://github.com/srn/hyperx-cloud-flight-wireless) | MIT | HyperX Cloud Flight Wireless battery report (`21 FF 05`, millivolts) |
| [Sapd/HeadsetControl](https://github.com/Sapd/HeadsetControl) | GPL-3.0 (facts only) | Cross-check of the HyperX headset protocols; PIDs and voltage curves of the Logitech G headsets |

> [!IMPORTANT]
> This project is **not affiliated with or endorsed** by AJAZZ, Attack Shark, Logitech, Razer, SteelSeries, HyperX, Glorious, Pulsar, LAMZU, VXE, ATK, VGN, Zaopin, Teevolution, Ninjutso, Darmoshark, WLmouse, G-Wolves, Endgame Gear, DAREU, Fantech, Redragon, VAXEE, BenQ ZOWIE, Finalmouse, Keychron, Corsair, MCHOSE, Rapoo or Apple. All trademarks belong to their respective owners.

## 💖 Support the project

Cheddar is **free and open source**, and it will stay that way. It was born because I wanted to see my mouse's battery on the Mac and nothing like it existed. If it's useful to you too, here are ways to support it (most of them free):

- ⭐ **Star the repo**: it helps other Mac users find it.
- 🖱️ **Report your mouse** with `--list`, even if it isn't supported yet. Every report brings a new driver closer.
- 🧪 **Try an experimental driver** and tell us whether the reading matches the official one.
- 🌍 **Improve a translation** or add a new language.
- 🛠️ **Contribute a driver** or an improvement ([how to start](CONTRIBUTING.md)).
- 📣 **Share it** in your mouse or Mac community.

And if you'd like to buy me a coffee, thank you very much! It helps buy mice from other brands to test them and add support:

<p align="center">
  <a href="https://ko-fi.com/wachitugo"><img src="https://ko-fi.com/img/githubbutton_sm.svg" alt="Buy me a coffee on Ko-fi"></a>
</p>

## License

[MIT](LICENSE) © 2026 Wachitugo
