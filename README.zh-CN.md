<div align="center">

[English](README.md) | [Español](README.es.md) | [Português](README.pt-BR.md) | **简体中文**

<img src="docs/images/app-icon.png" width="128" alt="Cheddar 图标">

# Cheddar

**在 macOS 菜单栏中查看游戏鼠标的电量与设置。**

多品牌、原生，无需厂商驱动。

[![macOS 13+](https://img.shields.io/badge/macOS-13%2B-000000?logo=apple&logoColor=white)](#系统要求)
[![Swift](https://img.shields.io/badge/Swift-5.9%2B-F05138?logo=swift&logoColor=white)](https://swift.org)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](LICENSE)
[![零依赖](https://img.shields.io/badge/dependencies-0-brightgreen)](#工作原理)
[![Build](https://github.com/Wachitugo/cheddar/actions/workflows/build.yml/badge.svg)](https://github.com/Wachitugo/cheddar/actions/workflows/build.yml)
[![Windows beta](https://github.com/Wachitugo/cheddar/actions/workflows/windows.yml/badge.svg)](https://github.com/Wachitugo/cheddar/actions/workflows/windows.yml)

### 下载

<a href="https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar.dmg"><img src="https://img.shields.io/badge/下载_macOS_版-.dmg-FFB020?style=for-the-badge&logo=apple&logoColor=white" alt="下载 macOS 版（.dmg）"></a>
<a href="https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-Setup.exe"><img src="https://img.shields.io/badge/下载_Windows_版_(测试版)-安装程序_.exe-0078D4?style=for-the-badge&logo=windows&logoColor=white" alt="下载 Windows 版（测试版）— 安装程序"></a>

<sub>macOS 13 或更高版本（Apple 芯片和 Intel）· Windows 10/11 <b>测试版</b>（x64 安装程序 · <a href="https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-Setup-arm64.exe">ARM64 安装程序</a> · <a href="https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-Windows.zip">便携版 .zip</a>）· <a href="#安装">安装方法</a> · <a href="https://github.com/Wachitugo/cheddar/releases">所有版本</a></sub>

<img src="docs/images/menu-preview.png" width="420" alt="显示多个鼠标的 Cheddar 菜单">

<sub>预览图由 <code>make previews</code> 使用示例数据生成。</sub>

</div>

---

游戏鼠标厂商（AJAZZ、Attack Shark、Razer……）很少为 Mac 提供软件，而 macOS 也不显示使用 2.4 GHz 接收器的鼠标电量。**Cheddar** 🧀 通过 HID 直接与接收器通信，在菜单栏中显示电量百分比，无需安装厂商的驱动或后台进程。

## 目录

- [功能](#功能)
- [兼容性](#兼容性)
- [平台](#平台)
- [Windows（测试版）](#windows测试版)
- [安装](#安装)
- [使用](#使用)
- [主窗口](#主窗口)
- [启动动画](#启动动画)
- [偏好设置](#偏好设置)
- [语言](#语言)
- [更新](#更新)
- [测量 DPI](#测量-dpi)
- [命令行](#命令行)
- [软件设置](#软件设置)
- [鼠标硬件设置（开发中）](#鼠标硬件设置开发中)
- [工作原理](#工作原理)
- [常见问题](#常见问题)
- [路线图](#路线图)
- [参与贡献](#参与贡献)
- [社区测试者](#社区测试者)
- [致谢](#致谢)
- [💖 支持本项目](#-支持本项目)
- [许可证](#许可证)

## 功能

- 🖱️ **多品牌**：每个接收器家族一个驱动（AJAZZ、SteelSeries、HyperX、Glorious、Pulsar、VXE/ATK、LAMZU、Attack Shark、Logitech、Razer、Ninjutso、Darmoshark 以及蓝牙鼠标）。
- ⌨️ **也支持键盘**：蓝牙键盘（Keychron、MX Keys、妙控键盘、NuPhy、Lofree…）以及使用标准 HID 用途报告电量的键盘，与鼠标分组显示，还可以单独设置低电量阈值。和其他功能一样只读（[详情](#键盘)）。
- 🎧 **也支持耳机**（macOS）：HyperX（Cloud Flight、Cloud II、Cloud Alpha 和 Cloud III S Wireless）和 Logitech G（G733、G933、G935、G533、PRO、PRO X 和 PRO X 2）无线耳机，带有耳机图标并单独分组。和其他功能一样只读（[详情](#耳机)）。
- 📊 **同时支持多个鼠标**：每个设备一张卡片，显示电量、充电状态和上次读取时间。
- 🎯 **专属菜单栏图标**：一个随电量填充的鼠标图标，不会与 Mac 本身的电池混淆。电量低时变为红色。
- 🔔 **低电量提醒**，阈值可调（每个鼠标只通知一次，不会刷屏）。
- 🎉 **更新提醒**：有新版本时菜单会提示，并附带更新说明和下载按钮。
- 🔌 **热插拔**：连接或断开接收器时立即识别。
- 😴 **鼠标休眠**：保留上次读数并以淡色显示。
- 📏 **测量 DPI**：用一把尺子算出传感器的真实 DPI，无需厂商驱动（[原理](#测量-dpi)）。
- 🔒 **只读，无需特殊权限**：读取电量不需要“输入监控”权限，也不需要管理员密码；应用只会连接 `api.github.com` 检查更新（可以关闭），绝不发送关于你或你鼠标的任何数据。测量功能以及按键和滚动设置只在使用时才请求权限。
- 🌍 **支持你的语言**：English、Español、Português (Brasil) 和简体中文，跟随系统或在偏好设置中选择（[详情](#语言)）。
- 🪶 **轻量**：原生 Swift（AppKit + SwiftUI），通用二进制（Apple 芯片 + Intel），零依赖。
- ⌨️ **命令行模式**（`--print`、`--list`），用于诊断和报告新鼠标。
- 🎛️ **适用于任何鼠标的软件设置**：关闭加速、灵敏度、侧键（后退/前进、调度中心、快捷键……）、仅反转鼠标滚动方向、线性滚动（[详情](#软件设置)）。
- 📈 **测量回报率**：鼠标每秒实际发送的报告数。
- ⚙️ **为硬件设置做好准备**：保存在鼠标内存中的 DPI 档位、回报率和按键设置的架构已经就绪，将在协议验证后按型号逐步启用。

<p align="center"><img src="docs/images/statusbar-preview.png" width="420" alt="菜单栏图标样式"></p>

## 兼容性

| 状态 | 含义 |
|:--:|---|
| ✅ | **已验证**：已在真实硬件上测试 |
| 🧪 | **实验性**：根据其他项目的文档实现，尚未在硬件上测试。[帮我们验证！](#帮忙验证你的鼠标) |
| 🔜 | **计划中**：欢迎贡献 |

| 品牌 | 型号 / 接收器 | VID:PID | 状态 | 来源 |
|---|---|---|:--:|---|
| **AJAZZ** | AJ159 Pro，使用 "AJAZZ 2.4G 8K" 接收器 ¹ | `3151:402D` | ✅ | ajazz-control-center, BatteryTray |
| AJAZZ | AJ159 APEX（8K 底座）及其他 SONiX "8K" 接收器 | `3151:5007`, 名称含 "8K" 的 `3151:*` | 🧪 | BatteryTray（Rongyuan 接收器） |
| AJAZZ | AJ159，Compx 接收器（无线 / 有线） | `248A:5B2F`, `248A:5B2E` | 🧪 | aj159-battery-plasmoid |
| AJAZZ | AJ159P / AJ159 Pro 和 AJ179 V2 MAX，XCTECH 芯片（接收器和有线） | `249A:5C2F`；有线 `248A:5C2E`, `248A:5D2E` | 🧪 | Ajazz-AJ159P-Linux, HaloBattery, Wireless-Device-Battery-Monitor（仅事实） |
| AJAZZ | AJ139 V2 MC（接收器 / 有线） | `A8A5:2255`, `A8A4:2255` | 🧪 | ajazz-aj139-macos |
| AJAZZ | AJ200 / AJ200P "NL AI"（接收器） | `363C:ED00`, `ED05`, `ED08`, `ED0A`, `ED0C`, `ED1C`, `ED1E`, `ED26`, `FC08`, `FC0A`, `FC0C`, `FC1C`, `FC1E`, `FC26` | 🧪 | OpenMouse mouse-protocol（仅事实） |
| AJAZZ | AJ199 4K, AJ179 V2（Compx 接收器） | `3554:F567`, `F514` | 🧪 | Wireless-Device-Battery-Monitor（仅事实） |
| Rongyuan / ROYUAN | Rongyuan 家族 2.4G 接收器 (Akko, MonsGeek, Epomaker, Dareu, Attack Shark R3…) ² | 88 个 PID，来自 `3151`, `0C45`, `05AC`… | 🧪 | BatteryTray |
| **Attack Shark** | X11, X3, X6, R1, V3 Pro, V6, G3（Xenta 接收器；也支持有线） | `1D57:FA60`, `FA62`, `FA65`；有线 `FA55`, `2155` | 🧪 | Attack-Shark-Battery-KDE, attackshark-battery-windows, BatteryTray |
| Attack Shark | **X8 系列**： X8 SE, X8 Pro（Xenta / 8K 接收器；X8 Pro 有线） | `1D57:FA60`, `FA62`, `FA65`；有线 `1D57:2126` | 🧪 | BatteryTray, BrimDeck, Wireless-Device-Battery-Monitor (frames) |
| Attack Shark | **X8 Plus**（Xenta 接收器，型号代码 `06`） | `1D57:FA60` | ✅ | 由 [@FCollante](https://github.com/FCollante) 验证（[#1](https://github.com/Wachitugo/cheddar/issues/1)） |
| Attack Shark | **X8 Ultra / R11 Ultra**（共用 Compx 8K 接收器 / 有线） | `3554:FB44`, `3554:FB43` | 🧪 | rescue-whale, HaloBattery |
| Attack Shark | R5 Ultra, R6, R8, M5 Ultra (Sinowealth) | `373E:0046`, `0047`, `0021`, `0022`, `003A`, `003B`, `0050`, `0051` | 🧪 | HaloBattery, attack-shark-r6-cli（仅事实） |
| **Logitech** | Lightspeed 接收器 (`C539`, `C53A`, `C53D`, `C53F`, `C541`, `C545`, `C547`, `C54D`), Unifying (`C52B`, `C532`), Nano (`C52F`, `C534`, `C531`…), Bolt (`C548`) 和 PRO X3 (`C54F`, `C0A9`)： G Pro X Superlight 1/2, G502 X, G305, G703/G903, MX Master 3/3S, MX Anywhere… | `046D:*` | 🧪 | Solaar（仅事实）, HaloBattery |
| Logitech | **G 系列耳机**（USB 接收器，HID++）：G733 (`0AB5`, `0AFE`, `0B1F`)、G933 (`0A5B`)、G935 (`0A87`)、G533 (`0A66`)、G PRO (`0AA7`)、G PRO X (`0AAA`, `0ABA`)、G PRO X 2 (`0AFB`, `0AFC`) | `046D:*`（集合 `FF43:0202`） | 🧪 | HeadsetControl（仅事实）, Solaar（仅事实） |
| **Razer** | Viper V2/V3 Pro, DeathAdder V3 Pro/HyperSpeed, Basilisk V3 Pro/X HyperSpeed, Orochi V2, Naga V2 Pro, Cobra Pro, HyperSpeed 接收器……（90 字节报告） | `1532:*` | 🧪 | openrazer（仅事实） |
| **SteelSeries** | Aerox 3 / 5 / 9 Wireless, Prime (Mini) Wireless | `1038:1838`, `183A`, `1878`, `187A`, `1852`, `1854`, `185C`, `185E`, `1860`, `1862`, `1858`, `185A`, `1874`, `1876`, `1840`, `1842`, `1848`, `184A` | 🧪 | rivalcfg, HaloBattery |
| SteelSeries | Rival 3 Wireless（第 1 和第 2 代）, Rival 650 Wireless | `1038:1830`, `1872`, `1726`, `172B` | 🧪 | rivalcfg |
| **HyperX** | Pulsefire Haste Wireless（接收器 / 有线） | `03F0:028E`, `03F0:048E` | 🧪 | haste-control |
| HyperX | Pulsefire Haste 2 Wireless, Haste 2 Mini, Haste 2 Core Wireless, Pulsefire Saga Pro | `03F0:0D97`, `0F98`, `0DA0`, `0AB5`, `06BF` | 🧪 | HaloBattery, ngenuity-linux-cli |
| HyperX | Pulsefire Dart（接收器） | `0951:16E1` | 🧪 | hyperx_pulsefire_dart_reverse_engineering |
| HyperX | **Cloud Flight Wireless** 耳机 | `0951:1723` | ✅ | 由 [@Perrogamer777](https://github.com/Perrogamer777) 验证 |
| HyperX | Cloud Flight Wireless 耳机（其他 PID） | `0951:16C4` | 🧪 | HyperHeadset, hyperx-cloud-flight, hyperx-cloud-flight-wireless, HeadsetControl（仅事实） |
| HyperX | Cloud II Wireless 耳机（HP 版本） | `03F0:0696`, `03F0:018B` | 🧪 | HyperHeadset, HeadsetControl（仅事实） |
| HyperX | Cloud Alpha Wireless 耳机 | `03F0:098D` | 🧪 | HyperHeadset, HeadsetControl（仅事实） |
| HyperX | Cloud III S Wireless 耳机 | `03F0:02CC` | 🧪 | HyperHeadset, HeadsetControl（仅事实） |
| **Glorious** | Model O、O-、D 和 D- Wireless（接收器和有线） | `258A:2022`, `2024`, `2023`, `2025`, `2011`, `2013`, `2012`, `2014` | 🧪 | HaloBattery, mxw |
| Glorious | 第二代： Model O 2 Wireless, Model O PRO Wireless, Model D 2 PRO | `258A:2033`, `2027`, `2034`, `2036`, `201A` | 🧪 | GloriousBatteryMonitor-Go, Wireless-Device-Battery-Monitor（仅事实） |
| **WLmouse** | Beast X, Beast X Max, Beast X Mini Pro | `36A7:A887`, `A880`, `A881`, `A868` | 🧪 | mouse-battery-tray，经由 HaloBattery |
| **G-Wolves** | 共用 8K 接收器； HTS Plus, Lycan, HTXU, Fenrir Pro/Asym, HTX Mini, WARG, HTM Plus, HSK Pro 2.0 | `33E4:3854` 及各型号的 PID | 🧪 | mouse.xyz，经由 HaloBattery |
| **Endgame Gear** | XM2we | `3367:1961` | 🧪 | xm2we-linux，经由 HaloBattery |
| **DAREU** | A950（Compx 接收器） | `260D:1074`, `1084` | 🧪 | MousePower，经由 HaloBattery |
| **Fantech** / Redragon | Helios Go XD5（有线 / 接收器）, Redragon Invader Pro | `25A7:FA7B`, `FA7C`, `FA7E` | 🧪 | xd5-go-web，经由 HaloBattery |
| **VAXEE** | XE-S、E1 及其他无线型号（VXD 接收器） | `3057:*`（页 `FF05`） | 🧪 | VAXEE web driver，经由 HaloBattery |
| **ZOWIE** | EC-CW（接收器 / 有线）, U2, DW 系列 | `04A5:8006`, `8005`, `8008`, `800A` | 🧪 | zowie-battery-tray，经由 HaloBattery |
| **Finalmouse** | UltralightX (dongle) | `361D:0100` | 🧪 | XPanel，经由 HaloBattery |
| **Keychron** | M5、Ultra-Link 8K 和 Link-KM 接收器 | `3434:D048`, `D028`, `D026` | 🧪 | keychron-battery-dkms，经由 HaloBattery |
| **Pulsar** | X2 V2 / X2H / Xlite V3, X2 CrazyLight, X2N CrazyLight, TenZ, 8K Dongle Gen.2 / 8K Link（接收器所连的具体型号从鼠标读取：约 40 款 XS-1 型号） | `3710:5406`, `5501`, `5504`, `3414`, `3415`, `3510`, `3554:F507`, `F508`, `F509` | 🧪 | vxe-mouse-battery, HaloBattery |
| Pulsar | X2 V3 Mini（SONiX，8K 接收器 / 有线） | `3710:5403`, `3402` | 🧪 | pulsar-x3-python，经由 HaloBattery |
| **VXE / ATK** | VXE R1 Pro / Pro Max / SE+, VXE MAD R, ATK X1 Pro / Ultimate, ATK Fire X 8K, A9 Ultimate / SE / Air+, Dragonfly A9 NB Ultra, U2 Ultra | `3554:F58A`, `F58C`, `F58E`, `F58F`, `373B:1272`, `1273`, `1085`, `104D`, `1040`, `103F`, `101A`, `1286`, `101B`, `1278`, `111A`, `11B6`, `11D9`, `10C9`, `1279`, `11F4` | 🧪 | vxe-mouse-battery, HaloBattery, Wireless-Device-Battery-Monitor（仅事实） |
| **LAMZU** | Atlantis V2, Atlantis / Thorn (4K)（Compx 接收器） | `3554:F50D`, `F50F`, `F510` | 🧪 | HaloBattery |
| LAMZU | Maya X（8K 接收器 / 有线） | `373E:001E`, `001C` | 🧪 | HaloBattery |
| **VGN** | Dragonfly 4K, F1 / F1 SE, F2 Pro Max / Ultra+ / Master, Y2 Ultra / Master / Pro Max, UFO Pro / Ultra | `3554:F505`, `F506`, `F503`, `FB50`, `F50B`, `FB3E`, `FB49`, `FB4A`, `FB4B`, `FB52`, `FB54`, `FB56`, `FB58` | 🧪 | HaloBattery, Wireless-Device-Battery-Monitor（仅事实） |
| VGN | Dragonfly F2 MasterGT / Turbo / Turbo+, 3 Mini SE+, 3 MasterGT, Y2 V2 MasterGT, F1 V2 SE+ | `391D:102D`, `1039`, `1A05`, `1A1A`, `1A2F`, `1A30`, `1A31`, `1A32` | 🧪 | Wireless-Device-Battery-Monitor（仅事实） |
| VGN | Dragonfly 3 Pro（AJ139 协议） | `391D:1A03` | 🧪 | Wireless-Device-Battery-Monitor（仅事实） |
| **Zaopin** | Z2 4K, Z2 (1K) | `3554:F527`, `F526`, `F524` | 🧪 | HaloBattery |
| **Teevolution** | Terra Pro | `3554:F523`, `F520` | 🧪 | HaloBattery |
| **HATOR** | Quasar 3 PRO / Ultra / Ultima / 3WL / 3UL, Pulsar 3 Ultra / PRO | `379A:3328`, `0CEC`, `3319`, `0CF0`, `3308`, `3901`, `3904` | 🧪 | Wireless-Device-Battery-Monitor（仅事实） |
| **Redragon** | M991 / K1NG Max, M916 Pro / M913（Compx 接收器） | `3554:F5D5`, `F55D`, `F55E` | 🧪 | HaloBattery |
| **Corsair** | Sabre v2 Pro Ultralight / MG（Compx 接收器） | `1B1C:2B2A`, `2B34` | 🧪 | HaloBattery, Wireless-Device-Battery-Monitor（仅事实） |
| **Hitscan** | Hyperlight（8K 接收器、2.4 GHz 和有线；X 和 N 为有线） | `3770:0300`, `0200`, `0100`, `0136`, `0194` | 🧪 | HaloBattery, Wireless-Device-Battery-Monitor（仅事实） |
| 其他 Compx 品牌 | Scyrox V6 / V8, Cougar Revenger Pro (4K), Kysona M600, Pwnage Symm 3, CHERRY XTRFY, ENDORFY LIV (Plus), HECATE（有线）, Dark Project, GravaStar Mercury, Kreo Anzu, Lofree Hypace, Ardor Gaming, Force One, IO Aurora, Red Square Kiro, DELUX, Akko, MpandaMouse, Monka | `3554:F5F7`, `F5F6`, `F5DF`, `F5DE`, `F5DC`, `F57C`, `F57D`, `3662:2012`, `046A:0330`, `3299:00A7`, `3738:00B0`, `35BB:D3FA`, `D3FC`, `D3FD` 及其他 `3554:*` | 🧪 | Wireless-Device-Battery-Monitor（仅事实）, HaloBattery |
| 其他 Compx 接收器 | 任何带有 16–17 字节 `FF02:0002` 集合的 `3554` / `373B` / `3710` / `391D` / `379A` 鼠标（排除 AULA 键盘 / `3554:FA09`） | `3554:*`, `373B:*`, `3710:*`, `391D:*`, `379A:*` | 🧪 通用 | vxe-mouse-battery |
| **Ninjutso** | Sora V3, Ten / Ten Air | `093A:EB02`, `E010`, `EB01`, `E020` | 🧪 | HaloBattery, ninjutso-battery-tray |
| Ninjutso | Sora V2; **Sprime** PM1（相同协议） | `1915:AE1C`, `AE11`; `1915:AC1C`, `AD8C`, `AC11`, `AC12`, `AC13` | 🧪 | NinjaForce web app, Sora_tray, Wireless-Device-Battery-Monitor（仅事实） |
| **Darmoshark** | N5、M3 PRO 及其他使用 "1K NRF Receiver" 的型号 | `1915:0723`, `0725`, `0734`；有线 `073C`, `072D` | 🧪 | darmoshark-battery, Wireless-Device-Battery-Monitor（仅事实） |
| **ASUS** | ROG Gladius III (Wireless / Aimpoint / Eva 2), Chakram (X), Harpe Ace Aim Lab, Keris Wireless (Aimpoint / EVA), Spatha X, Pugio II, Strix Impact II Wireless, TUF M4 Wireless, TX Gaming Mouse (Mini) | `0B05:1A72`, `1A70`, `1B0C`, `1B0A`, `197F`, `197D`, `1A1A`, `1A18`, `1A94`, `1A92`, `1A68`, `1A66`, `1979`, `1977`, `19F4`, `1A8D`, `1AF5`, `1AF3`, `1C5A`, `1C57`, `1C56`, `18E5`, `18E3`, `1960`, `195E`, `1A59`, `1A57`, `1908`, `1906`, `1949`, `1947` | 🧪 | G-Helper（仅事实），经由 HaloBattery |
| **Cooler Master** | MM712, MM731（共用接收器 / 有线） | `2516:01B7`, `0169`, `0167` | 🧪 | coolermaster-usb-protocol, MM731-Controller，经由 HaloBattery |
| **CHERRY** | MX 3.0S Wireless（接收器 / 有线） | `046A:00EA`, `00E3` | 🧪 | BatteryWatch，经由 HaloBattery |
| **Machenike** | L7 Arctic / L7 Mix（接收器 / 有线） | `248A:FF4C`, `FF4E` | 🧪 | L7 Mix 官方应用，经由 HaloBattery |
| **MSI** | VERSA PRO Wireless, VERSA 300 Elite Wireless, Clutch GM31 Lightweight Wireless | `0DB0:1FC6`, `9E22`, `0D3C`, `0D3B` | 🧪 | HaloBattery |
| **Bluetooth** | 系统已识别的鼠标**和键盘**：妙控鼠标/键盘、Keychron、MX Keys、NuPhy、Lofree…（macOS `BatteryPercent`，Windows `DEVPKEY_Bluetooth_Battery`） | — | ✅ macOS 原生机制 · 🧪 Windows | — |
| **标准 HID 电量** | 任何报告 Battery Strength（`0x06:0x20`）或 Battery System（`0x85`）的鼠标或键盘 | 任意 | 🧪 通用，只读（仅 `GET_REPORT`） | USB HID Usage Tables |
| Keychron | **Link** 接收器（键盘）：已识别，暂不支持读取电量：[在 #2 帮助我们](https://github.com/Wachitugo/cheddar/issues/2) | `3434:D031` | 🔜 | — |
| Corsair | Dark Core RGB Pro SE, M65 RGB Ultra Wireless, M75 Wireless（"bragi" 协议） | `1B1C:1B7F`, `1BA6`, `1BB5`, `1BDC` | 🔜 | ckb-next / OpenLinkHub，经由 HaloBattery |
| **MCHOSE** | L7 / M7 / A7 / K7（字节反转）, G7 | `5253:*`, `A8A5:2255` | 🔜 | mchose-linux，经由 HaloBattery |
| **Rapoo** | VT7, VT9 Pro（被动报告） | `24AE:1413`, `4613`, `185A` | 🔜 | RAPOO HUB，经由 HaloBattery |
| **G-Wolves**（旧协议） | VUK, HT-S2, Fenrir Max, HTS Ultra, HTR, HSK Pro/Plus/Lite, ACE… | `33E4:*` | 🔜 | mouse.xyz，经由 HaloBattery |
| Darmoshark（Telink 芯片 `248A:FF**`), Darmoshark / Orbital Pathfinder V1 (`1915:0746`, `0747`), LAMZU Tachi (`37B0:000C`), Roccat / Turtle Beach | — | — | 🔜 | 已有协议文档，但缺少测试和确认的 PID |
| AJAZZ AJ139P V3 MAX (`A8A5:2266`), HyperX Pulsefire Haste 2 Pro 4K, MSI Clutch GM41 (`0DB0:0D4C`, `0D4B`，被动报告）, ASUS ROG OMNI / Harpe II, Mad Catz, Sharkoon, Marvo, 按 PID 识别的 Vaxee | — | — | 🔜 | 需求未经硬件确认或没有公开协议 |

¹ **AJ179 Pro** 和 **Attack Shark R3** 也使用 `3151:402D` 接收器。Cheddar 通过产品名称区分它们：“AJAZZ 2.4G 8K”显示为 AJ159 Pro，“2.4G Wireless Mouse”显示为 Attack Shark R3。具体型号（AJ159 Pro 还是 AJ179 Pro）只能通过鼠标唤醒时响应的 ID 查询读取，目前尚未实现。

² 只查询鼠标接收器的 `FFFF:0002` 集合；已知的键盘接收器会被排除。

> [!NOTE]
> 实验性驱动默认开启。如果某个驱动出现问题，可以在 **偏好设置 → 设备** 中关闭。

### 键盘

从 1.4.0 起，Cheddar 会在鼠标旁边显示键盘，带有键盘图标，并在**设备**中归为**键盘**一组。它可以读取：

- **蓝牙键盘**：macOS 或 Windows 已知的电量（即蓝牙菜单中的电量），不会向键盘发送任何内容。
- **使用标准 HID 电量的键盘**（Battery Strength / Battery System），仅使用 `GET_REPORT`。
- **Keychron 2.4 GHz**（Link 接收器 `3434:D031`）：已识别，但其电量使用 Keychron 自有协议，暂不支持。如果你有，请在 [#2](https://github.com/Wachitugo/cheddar/issues/2) 分享 `Cheddar --list --verbose` 的输出。

每个设备都可以单独设置低电量阈值（macOS：*配置… → 电池*；Windows：*鼠标配置 → 按设备设置低电量提醒*）。Cheddar 绝不会更改键盘的设置。

### 耳机

Cheddar 会在鼠标和键盘旁边显示无线耳机（目前仅限 macOS），带有耳机图标，并在**设备**中归为**耳机**一组。和键盘一样，耳机是**只读**的：Cheddar 只查询电量和充电状态，绝不会更改其设置，因此**配置…**中只有**电池**标签页（可单独设置该耳机的低电量阈值）。

- **HyperX Cloud II、Cloud Alpha 和 Cloud III S Wireless**（🧪）：耳机直接报告电量百分比以及是否在充电。
- **HyperX Cloud Flight Wireless**：耳机报告的是电池**电压**，由 Cheddar 换算成百分比。它不会报告是否在充电，所以 Cheddar 通过电压来判断，插上充电线后 5–10 秒才能检测到。充电时的电压来自充电器，无法反映电量，因此显示的是**充电前最后一次读到的电量**（如果还没有读数则显示 `--`）。
- **Logitech G733、G933、G935、G533、G PRO、PRO X 和 PRO X 2**（🧪，USB 接收器）：耳机通过 HID++ 报告电池电压以及是否在充电，Cheddar 按机型系列使用各自的曲线把电压换算成百分比。

### 帮忙验证你的鼠标

你有 🧪 列表中的鼠标吗？运行 `--print`（见[命令行](#命令行)），然后带着结果提交一个[设备 issue](https://github.com/Wachitugo/cheddar/issues/new?template=new_device.yml)。如果读数与官方软件一致，该驱动就会升级为 ✅。

## 平台

| 平台 | 状态 | 下载 | 说明 |
|---|---|---|---|
| **macOS 13+**（Apple 芯片和 Intel） | ✅ 稳定版 | [`Cheddar.dmg`](https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar.dmg) | 菜单栏和主窗口、软件设置、测量 DPI/回报率 |
| **Windows 10/11**（x64 和 ARM64） | 🧪 测试版，未经硬件测试 | [`Cheddar-Setup.exe`](https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-Setup.exe)（安装程序）· [便携版 `.zip`](https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-Windows.zip) | 系统托盘、相同驱动、测量 DPI/回报率，[详情](windows/README.md) |

## Windows（测试版）

Cheddar 也有 **Windows** 版本：带独立窗口的应用，系统托盘图标显示鼠标电量，与 macOS 使用**相同的驱动**（只读），提供低电量提醒、基于 Raw Input 的 DPI 和回报率测量、开机自启、更新提醒、同样的四种语言，以及命令行模式（`Cheddar.exe --print | more`、`--list`）。

<p align="center"><img src="docs/images/windows-main.png" width="720" alt="Cheddar Windows 版：“设备”页面，每个鼠标一张卡片"></p>

窗口左侧是导航栏：**设备**（每个鼠标一张卡片，显示电量、低电量时变红的电量条、充电状态和最近读取时间）、**工具**（测量 DPI 和回报率）、**鼠标配置**（硬件设置以及如何帮助启用）、**偏好设置**和**关于**。它跟随 Windows 的浅色/深色主题，并记住窗口大小和位置。关闭窗口后 Cheddar 会留在托盘中（点击图标即可重新打开），也可以设置为直接退出；随 Windows 启动时只在托盘中运行。

**一直可见:** 电量会显示在任务栏的 Cheddar 按钮上(彩色进度条 + 数字角标)以及托盘图标中。如果 Windows 把图标藏在 **^** 后面,Cheddar 会教你如何固定它。还有一个绘制在任务栏上的实验性小组件(偏好设置 → 任务栏)。

<p align="center"><img src="docs/images/windows-taskbar.png" width="720" alt="通知区域旁的实验性电量小组件，大小与任务栏时钟相同"></p>

1. 下载安装程序：[`Cheddar-Setup.exe`](https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-Setup.exe)（x64）或 [`Cheddar-Setup-arm64.exe`](https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-Setup-arm64.exe)（ARM 版 Windows）。
2. 打开它。如果出现 **“Windows 已保护你的电脑”**（SmartScreen），点击 **更多信息 → 仍要运行**：Cheddar 暂时还没有付费的微软签名。
3. 按照安装向导操作（English、Español、Português 或简体中文）。它**只为当前用户安装，不需要管理员权限**，安装位置为 `%LOCALAPPDATA%\Programs\Cheddar`，会把 Cheddar 添加到**开始菜单**，并可按需创建桌面快捷方式和**开机自启**。
4. 安装完成后 Cheddar 会打开主窗口。以后可从**开始菜单**打开；它的图标也会留在时钟旁边（或 **^** 箭头里）。

更新时运行新的安装程序即可：它会关闭 Cheddar 并替换旧版本，保留你的偏好设置。卸载：**设置 → 应用 → 已安装的应用 → Cheddar → 卸载**。

**便携版：** 如果不想安装，可以下载 [`Cheddar-Windows.zip`](https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-Windows.zip)（[ARM64](https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-Windows-arm64.zip)），解压后打开 `Cheddar.exe`。它是单个独立的 `.exe`：不安装 .NET 或驱动。

> ⚠️ **测试版，未经硬件测试：** 它能在 GitHub Actions 上编译并通过测试，但还没有在真实鼠标上运行过。如果你有 Windows 电脑，请按照[测试指南](docs/WINDOWS-BETA-TESTING.zh-CN.md)（10 分钟）操作，并告诉我们结果。指南还介绍了如何用 Wireshark + USBPcap **抓取**鼠标官方软件的**协议**，让 Cheddar 学会配置它。

更多技术信息：[windows/README.md](windows/README.md)。

## 安装

### 系统要求

- macOS 13 Ventura 或更高版本
- 搭载 Apple 芯片或 Intel 处理器的 Mac

### 安装应用（推荐）

1. **下载 [Cheddar.dmg](https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar.dmg)**：始终是最新版本。
2. 打开它，**将 Cheddar 拖到“应用程序”文件夹**。
3. **首次打开时**，macOS 会阻止它，因为 Cheddar 没有经过 Apple 公证（这是一个免费项目，没有付费的 Developer ID）。可以选择以下任一方式打开：
   - 在“应用程序”中**右键点按**（或按住 Control 点按）Cheddar → **打开** → **打开**。
   - 或前往 **系统设置 → 隐私与安全性**，在 Cheddar 的提示旁点按 **仍要打开**。
   - 或在终端中运行：

     ```sh
     xattr -dr com.apple.quarantine /Applications/Cheddar.app
     ```

之后菜单栏中会出现鼠标图标。要让它自动启动，请打开 **偏好设置 → 登录时打开**。

> [!TIP]
> 更喜欢 zip？下载 [Cheddar-macOS.zip](https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-macOS.zip)，解压后把应用移到“应用程序”文件夹。首次打开的步骤相同。

### 开发者：从源码编译

需要 Xcode Command Line Tools（`xcode-select --install`），不需要完整的 Xcode。

```sh
git clone https://github.com/Wachitugo/cheddar.git
cd cheddar
make install      # 编译、复制到 /Applications 并打开
```

| 命令 | 作用 |
|---|---|
| `make build` | 编译 `build/Cheddar.app`（通用二进制） |
| `make run` | 编译并打开应用 |
| `make test` | 运行驱动测试和翻译检查 |
| `make install` / `make uninstall` | 安装到 `/Applications`，或连同偏好设置一起删除 |
| `make dmg` | 生成 `dist/Cheddar.dmg`（带背景和“应用程序”快捷方式） |
| `make dist` | 生成 `dist/Cheddar-macOS.zip` |
| `make release` | 同时生成两者，使用下载链接所用的固定文件名 |
| `make icon` / `make previews` | 重新生成图标和 README 图片 |

## 使用

打开应用后会显示[主窗口](#主窗口)，Cheddar 出现在程序坞中，菜单栏也会出现一个带百分比的鼠标图标。点击该图标会弹出一个精简菜单：

- **每个鼠标一张卡片**，显示电量、是否在充电以及读取时间。**配置…** 链接会在主窗口中打开该鼠标的设置。
- **打开 Cheddar**（⌘O）。
- **立即刷新**（⌘R）。
- **测量 DPI…**（⌘D）和**偏好设置…**（⌘,），会打开主窗口中对应的部分。
- **检查更新…**
- **退出 Cheddar**（⌥⌘Q），这是真正退出的唯一方式（见下文）。

应用会在启动时、打开菜单时、Mac 唤醒时以及按你设定的间隔读取电量。

## 主窗口

<p align="center"><img src="docs/images/mac-main.png" width="720" alt="macOS 上的 Cheddar 主窗口：设备部分，每个鼠标一张卡片"></p>

从 1.3.0 起，macOS 版 Cheddar 也有了窗口，与 Windows 版一致。侧边栏包括：

- **设备**：每个鼠标一张大卡片，显示电量、电量条（电量偏低时为橙色，低于阈值时为红色）、充电状态、上次读取时间、**已验证**或**实验性**状态，以及**配置…**按钮。
- **工具**：[测量 DPI](#测量-dpi) 和回报率。
- **设备设置**：每个鼠标的[软件设置](#软件设置)和硬件设置。
- **偏好设置**和**关于**（版本、更新、Ko-fi 和社区测试者）。

窗口会记住大小和位置，并跟随浅色/深色外观。**关闭窗口不会退出 Cheddar**：它会继续在菜单栏中读取电量。此外，**⌘Q**（以及程序坞中的**退出**）只会关闭窗口，Cheddar 会留在菜单栏中（默认也会离开程序坞）；第一次这样做时，菜单栏图标下方会弹出提示。要真正退出，请使用菜单栏菜单中的**退出 Cheddar**。注销、重新启动或关机以及安装程序仍会正常退出 Cheddar。更喜欢传统行为？请在*偏好设置 → 通用*中关闭 **⌘Q 会将 Cheddar 保留在菜单栏中**。

**程序坞图标**（*偏好设置 → 通用 → 程序坞*）：

| 选项 | 行为 |
|---|---|
| **仅在窗口打开时**（默认） | 打开窗口时显示图标，关闭窗口（或按 ⌘Q）时图标消失；Cheddar 会继续在菜单栏中运行。 |
| **始终** | 即使关闭窗口，Cheddar 也会留在程序坞中。点击图标打开窗口；右键点击可查看主鼠标的电量、**打开 Cheddar** 和**立即刷新**。 |
| **从不** | 仅在菜单栏中，与 Cheddar 1.2 相同。可从菜单打开窗口（⌘O）。 |

开启**在程序坞图标上显示低电量**（默认开启）后，当主鼠标电量处于或低于低电量阈值且未在充电时，程序坞图标会显示带百分比的标记。

只有固定在程序坞中的应用，退出后图标才会保留在程序坞中。在*偏好设置 → 通用 → 程序坞*中点击**在程序坞中保留**即可固定 Cheddar（程序坞图标设置为**始终**时显示），点击**从程序坞中移除**可取消固定。程序坞会重新载入约一秒钟；Cheddar 绝不会自行更改程序坞。

Cheddar 在登录时启动（或使用 `--background`）时不会打开窗口：它会出现在菜单栏中（如果设置为**始终**，也会出现在程序坞中）。从访达或聚焦搜索再次打开 Cheddar 会将窗口置于最前。

<details><summary>深色模式</summary>

<p align="center"><img src="docs/images/mac-main-dark.png" width="720" alt="深色模式下的 Cheddar 主窗口"></p>
</details>

## 启动动画

<p align="center"><img src="docs/images/splash.gif" alt="Cheddar 启动动画" width="320"></p>

打开 Cheddar 时（macOS 和 Windows），图标会在首次电量读取完成期间（1–2 秒）被奶酪填满。点击或按 <kbd>Esc</kbd> 可跳过；随系统启动时不会显示；遵循**减弱动态效果**设置；也可以在**偏好设置 → 通用**中关闭。

## 偏好设置

| 分区 | 选项 |
|---|---|
| **设备** | 已检测到的鼠标列表（品牌、VID:PID、驱动、状态）、菜单栏显示的鼠标（自动 = 电量最低的那个），以及是否启用实验性驱动 |
| **通用** | 登录时打开、启动动画、刷新间隔（30 秒、1、2 或 5 分钟）以及[语言](#语言) |
| **程序坞** | [程序坞图标](#主窗口)：仅在窗口打开时（默认）、始终或从不；以及在程序坞图标上显示低电量 |
| **菜单栏** | 图标样式（带电量的鼠标、系统符号或仅文字），以及是否显示百分比 |
| **低电量** | 阈值（5–50%）和通知。低于阈值显示红色，低于两倍阈值显示橙色 |
| **更新** | 自动检查更新（默认开启）、上次检查时间和 *立即检查* 按钮 |

## 语言

Cheddar 支持 **English**、**Español**、**Português (Brasil)** 和**简体中文**。默认跟随系统语言（没有对应翻译时使用英文）。如需更改，请前往 **偏好设置 → 通用 → 语言**，然后点击 **重新启动 Cheddar**。Windows 测试版的偏好设置中也有同样的选项。

命令行模式（`--print`、`--list`……）始终使用英文，这样大家贴到 issue 里的输出格式都一致。想添加或改进翻译？请参阅 [CONTRIBUTING.zh-CN.md](CONTRIBUTING.zh-CN.md#翻译)。

## 更新

Cheddar 会在**启动时以及每天一次**检查新版本（如果距上次检查已超过 24 小时，Mac 唤醒时也会检查）。有新版本时：

- 菜单顶部会出现 **🎉 有可用更新：vX.Y.Z**，菜单栏图标上会出现一个小圆点。
- 点击后会打开一个窗口，显示更新说明以及 **下载**（下载 `.dmg`）、**稍后** 和 **跳过此版本** 按钮。
- 如果允许通知，每个版本只会收到**一次**提醒。

安装时，打开下载的 `.dmg`，把 Cheddar 拖到“应用程序”文件夹替换旧版本即可。也可以通过菜单中的 **检查更新…** 手动检查。

> 🔒 **隐私：** 这是 Cheddar 唯一的网络连接。它只访问 `https://api.github.com/repos/Wachitugo/cheddar/releases/latest`，不带 Cookie 或任何标识符，也绝不发送关于你或你鼠标的数据。可以在 *偏好设置 → 更新 → 自动检查更新* 中关闭。

> 👀 更想通过 GitHub 获取通知？在仓库页面点击 **Watch → Custom → Releases**。

## 测量 DPI

鼠标没有 Mac 版软件，又不知道当前是多少 DPI？从菜单（⌘D）或 **配置… → 性能** 打开 **测量 DPI…**：

1. 选择鼠标（或“所有鼠标”）和距离：5、10 或 15 厘米，或 2、4 或 6 英寸。
2. 在鼠标旁放一把尺子，点按 **开始**，然后沿直线将鼠标滑动这段距离。
3. 点按 **完成**（或按 Return / 空格键）。Cheddar 会显示按 50 取整的 DPI 和精确值。

建议测量 **3 次**：Cheddar 会显示平均值，并在结果相差超过 5% 时提醒你。

**原理。** Cheddar 累加传感器发送的原始计数（HID 报告的 X/Y 轴），再除以移动的英寸数。这些计数不经过 macOS 的指针加速，因此结果就是鼠标的真实 DPI。该工具**只测量，不会更改 DPI**。开启直线修正（angle snapping）或 Motion Sync 的鼠标可能有 ±3% 的误差。

**权限。** 为了读取原始移动数据，macOS 需要 **输入监控** 权限（*系统设置 → 隐私与安全性 → 输入监控*）。Cheddar 只在你使用该工具时请求权限，只在测量期间打开鼠标，不会“独占”鼠标（指针照常移动），也绝不读取键盘或保存任何内容，只会记住每个鼠标最后一次测得的 DPI。

## 命令行

```sh
APP=/Applications/Cheddar.app/Contents/MacOS/Cheddar

$APP --print   # 读取所有支持的鼠标电量
# [Verified] AJAZZ AJ159 Pro (AJAZZ / Attack Shark, 3151:402D): 100%

$APP --list    # 列出所有 HID 集合（用于报告新鼠标）
# VID:PID    Page:Usage  Transport   Driver                 Product · Interface collections
# 3151:402D  FFFF:0002   USB         ajazz-sonix-8k         AJAZZ 2.4G 8K · Collections: FFFF:0002, …

$APP --list --verbose   # 同时以十六进制打印每个接口的报告描述符

$APP --measure-dpi 10   # 移动鼠标 10 厘米测量 DPI（按 Enter 开始和结束）
# DPI ≈ 800 (exact: 803)

$APP --check-updates   # 显示本地版本、最新发布版本以及是否有更新
```

命令行输出始终为英文（见[语言](#语言)）。

> [!NOTE]
> `--measure-dpi` 需要你的终端应用（终端、iTerm……）拥有 *输入监控* 权限。

## 软件设置

由于大多数厂商没有 Mac 版软件，Cheddar 提供了**适用于任何鼠标的设置**，它们由 macOS 应用，不依赖厂商协议。这些设置位于 **偏好设置 → 鼠标** 以及 **配置…** 的 **Cheddar 设置** 标签页中。它们在 Cheddar 运行期间生效，点击 **恢复系统默认值** 即可全部还原。

| 设置 | 作用 | 权限 |
|---|---|---|
| 📏 **测量 DPI** | 用尺子测出传感器的真实 DPI（[详情](#测量-dpi)） | 输入监控 |
| 📈 **测量回报率** | 画圈移动鼠标 3 秒，统计每秒报告数（平均值、峰值和最接近的标准频率） | 输入监控 |
| 🎯 **关闭加速** | 1:1 移动，适合游戏 | — |
| 🎚️ **加速和灵敏度** | macOS 加速曲线（0–3）和灵敏度倍数（×0.25 – ×4） | — |
| 🖱️ **按键** | 按键 3（滚轮）、4 和 5（侧键）→ 后退、前进、调度中心、显示桌面、启动台、切换 App、自定义快捷键或停用。默认 4 = 后退，5 = 前进 | 辅助功能 |
| 🔃 **滚动** | **仅反转鼠标**的滚动方向（触控板不受影响）、滚动速度（×0.5 – ×5），以及无平滑、无加速的 N 行线性滚动 | 辅助功能 |

**为什么需要这些权限：**

- **输入监控：** 测量功能用它读取传感器的原始计数。只在测量时请求，并且只在测量期间打开鼠标。
- **辅助功能：** macOS 要求有此权限才能修改点击和滚动（通过 `CGEventTap`）。Cheddar 只拦截额外按键和滚轮，绝不拦截键盘。如果撤销权限，事件拦截会自动关闭，鼠标恢复正常。
- 加速和灵敏度无需权限：它们使用 `IOHIDServiceClientSetProperty`，也就是 macOS 应用自身鼠标速度偏好时所用的公开 IOKit API。

> [!NOTE]
> 按键和滚动设置对**所有鼠标**生效：macOS 无法可靠地识别每次点击来自哪个鼠标。滚动功能可以区分滚轮（离散事件）与触控板和妙控鼠标（连续事件）。灵敏度会改变 macOS 对鼠标分辨率的假设；如果对你的型号无效，请调整鼠标本身的 DPI。

## 鼠标硬件设置（开发中）

保存**在鼠标内存中**的设置需要厂商协议：

| | 软件（任何鼠标） | 硬件（视型号而定） |
|---|:--:|:--:|
| 指针加速和灵敏度 | ✅ | — |
| 额外按键和快捷键 | ✅（Cheddar 运行时） | 🔜 写入鼠标内存 |
| 滚动（反转、速度、线性） | ✅ | — |
| 测量 DPI 和回报率 | ✅ | — |
| DPI 档位、回报率 | — | 🔜 |
| LOD、按键去抖、直线修正、波纹控制、Motion Sync | — | 🔜 |
| 休眠时间、RGB、配置文件 | — | 🔜 |

> [!WARNING]
> **目前还没有任何型号启用了硬件设置。** 在 **配置…** 中，每项设置都会注明 *“需要厂商协议”*，以及该型号是有 *协议已记录，未验证*，还是暂无协议。DPI 和回报率旁边会显示测量值和一个 **测量** 按钮。

为什么？**使用 `3151:402D` 接收器的 AJ159 Pro 不响应其他 AJAZZ 型号已记录的配置协议**（它只响应电量查询）。发送未经验证的命令可能会把鼠标配置弄乱。要启用这些功能，需要**抓取官方软件**执行每项更改时的通信。具体方法见[抓取协议](CONTRIBUTING.zh-CN.md#抓取协议)。

## 工作原理

1. `IOHIDManager` 在**不打开设备**的情况下枚举 HID 设备，因此不需要 *输入监控* 权限，并在设备连接或断开时发出通知。
2. 每个集合都会与已注册的驱动（`DriverRegistry`）进行匹配，并检查接口的所有 usage pair，而不仅仅是主集合。第一个识别它的驱动负责处理，同一接收器的多个集合会被合并，避免重复显示鼠标。
3. 驱动**只**打开它需要的集合（通常是厂商自定义接口），并发送**状态查询**：feature report、带响应的 output report，或被动监听接收器本来就会发送的报告。
4. 读取在后台队列中进行，并设置较短的超时，所以休眠的鼠标绝不会让应用卡住。

[docs/PROTOCOL.md](docs/PROTOCOL.md)（英文）描述了每个接收器家族的协议，并附有真实数据帧示例。

## 常见问题

<details>
<summary><b>菜单栏显示 <code>--</code></b></summary>

- 确认接收器已连接、鼠标已打开。移动鼠标将其唤醒，然后点击 **立即刷新**。
- 运行 `--list`。如果你的接收器出现了但没有驱动（`-`），说明你的鼠标暂不支持：[报告给我们](https://github.com/Wachitugo/cheddar/issues/new?template=new_device.yml)。
- 如果是 🧪 驱动，请确认 **使用实验性驱动** 已开启。
</details>

<details>
<summary><b>数字显示为淡色</b></summary>

鼠标处于休眠或关闭状态，应用显示的是最后一次已知读数。鼠标一有响应就会恢复正常。
</details>

<details>
<summary><b>macOS 提示应用“无法打开”或“已损坏”</b></summary>

这是 Gatekeeper 的限制，因为应用没有经过 Apple 公证。运行 `xattr -dr com.apple.quarantine /Applications/Cheddar.app`，或右键点按 → **打开**。
</details>

<details>
<summary><b>“允许”按钮没有反应 / 更新后权限丢失</b></summary>

macOS 对每项权限**只弹出一次**请求。如果你之前已经回应过，或者应用的签名发生了变化（更新 *ad-hoc* 签名的版本时会出现这种情况），按钮就不会弹出任何内容。此时 Cheddar 会打开 **系统设置** 并显示操作步骤：

1. 前往 **系统设置 → 隐私与安全性 → 输入监控**（用于测量 DPI/回报率）或 **辅助功能**（用于按键和滚动）。
2. 在列表中打开 **Cheddar**。如果列表中没有，点按 **+** 并在“应用程序”中选择 `Cheddar.app`（提示中的 **在访达中显示 Cheddar** 按钮可以帮你快速找到并拖入）。
3. 如果已经打开，**用 − 移除**后重新添加：旧条目属于之前的版本。
4. 如果 macOS 要求，点击 **重新启动 Cheddar**。

如果关闭再打开开关仍然无效（从 1.0 或 1.1 更新后很常见），请在**终端**中重置权限后再试：

```sh
tccutil reset ListenEvent io.github.wachitugo.cheddar     # 输入监控
tccutil reset Accessibility io.github.wachitugo.cheddar   # 辅助功能
```

然后重新打开 Cheddar 并点击 **允许**：macOS 的授权请求会再次出现。

回到应用时提示会自动更新。使用稳定签名发布的版本在更新后会保留权限（见 [CONTRIBUTING](CONTRIBUTING.zh-CN.md#稳定签名与权限)）。
</details>

<details>
<summary><b>“登录时打开”不起作用</b></summary>

请先把应用移到 `/Applications` 再开启该选项。如果之后移动了应用，请关闭后重新开启。也可以在 **系统设置 → 通用 → 登录项** 中查看。
</details>

<details>
<summary><b>百分比与官方软件不一致</b></summary>

有些接收器按档位（10% 或 25%）报告电量，或者在鼠标充电时冻结读数。如果差距较大，请附上 `--print` 的输出提交一个 [bug](https://github.com/Wachitugo/cheddar/issues/new?template=bug_report.yml)。
</details>

## 路线图

- [x] 多品牌电量读取与热插拔检测
- [x] 低电量提醒、偏好设置和登录项
- [x] 配置架构（`ConfigurableDriver`，每个设备一个窗口）
- [x] 更新提醒
- [x] Windows 版（测试版）：系统托盘、相同驱动、测量 DPI/回报率
- [x] 应用和文档支持 English、Español、Português 和简体中文
- [ ] 在硬件上验证 🧪 驱动（Attack Shark、Logitech、Razer 及其他 AJAZZ 变体）
- [ ] AJAZZ 2.4G 8K 接收器的充电状态（候选字节已找到，尚待确认）
- [ ] 更多品牌：Corsair、MCHOSE、Rapoo、G-Wolves（旧协议）……（[欢迎贡献](CONTRIBUTING.zh-CN.md)）
- [ ] 在真实硬件上验证 Windows 测试版（[测试指南](docs/WINDOWS-BETA-TESTING.zh-CN.md)）
- [ ] 电量历史与放电曲线
- [ ] 使用 Apple Developer ID 签名和公证
- [ ] **鼠标配置**（DPI、回报率、按键、RGB、LOD……）。这些功能是**有意禁用**的：写入未经验证的命令可能会把鼠标配置弄乱。只有在从官方驱动抓取到协议并在真实硬件上测试后，才会按型号逐项启用。

## 参与贡献

欢迎贡献，尤其是**新驱动**、对实验性驱动的**验证**以及**翻译**！

- 请阅读[贡献指南](CONTRIBUTING.zh-CN.md)和[行为准则](CODE_OF_CONDUCT.md)。
- 要添加新品牌，请参阅 [docs/ADDING_A_DRIVER.zh-CN.md](docs/ADDING_A_DRIVER.zh-CN.md)。
- 要报告安全问题，请参阅 [SECURITY.md](SECURITY.md)。

## 社区测试者

感谢在自己的硬件上测试 Cheddar、把 🧪 驱动变成 ✅ 的朋友：

| 测试者 | 设备 | 平台 | 报告 |
|---|---|---|---|
| [@FCollante](https://github.com/FCollante) | Attack Shark X8 Plus（Xenta 接收器 `1D57:FA60`） | macOS | [#1](https://github.com/Wachitugo/cheddar/issues/1) |

你有 🧪 鼠标吗？欢迎帮忙验证，你的名字也会出现在这里。

## 致谢

Cheddar **重新实现**了其他项目公开记录的协议。**没有复制**任何项目的代码，只参考了它们对消息格式的描述：

| 项目 | 许可证 | 贡献 |
|---|---|---|
| [Aiacos/ajazz-control-center](https://github.com/Aiacos/ajazz-control-center) | GPL-3.0 | AJAZZ “2.4G 8K”接收器的 `0xF7` 查询 |
| [Rafael-Ibarra-Beltran/aj159-battery-plasmoid](https://github.com/Rafael-Ibarra-Beltran/aj159-battery-plasmoid) | MIT | AJAZZ Compx 接收器的 `0x0C` feature report |
| [Khabarovsk6000/Ajazz-AJ159P-Linux](https://github.com/Khabarovsk6000/Ajazz-AJ159P-Linux) | MIT | XCTECH 接收器的 `0x10` 查询和 `C0` 数据帧 |
| [Attack-Shark-Battery-KDE](https://gitlab.com/kxinha/Attack-Shark-Battery-KDE) 和 [daeoxide/attackshark-battery-windows](https://github.com/daeoxide/attackshark-battery-windows) | MIT | Attack Shark 的 `03 MM 40 ST NN` 被动数据帧 |
| [Solaar](https://github.com/pwr-Solaar/Solaar) | GPL-2.0 | HID++ 2.0 电量功能、HID++ 1.0 寄存器、Logitech 接收器 PID 以及 Logitech G 耳机 `0x1F20` ADC Measurement 标志位的参考（仅事实） |
| [openrazer](https://github.com/openrazer/openrazer) | GPL-2.0 (driver) | Razer 90 字节报告格式、PID 和 transaction ID（仅事实） |
| [qu1ncky/BatteryTray](https://github.com/qu1ncky/BatteryTray) | MIT | Rongyuan 接收器列表及 `0xF7` 查询各字节的含义 |
| [krisgfx9/Wireless-Device-Battery-Monitor](https://github.com/krisgfx9/Wireless-Device-Battery-Monitor) | GPL-3.0（仅事实） | Rongyuan 接收器的型号 ID 查询（AJ159 / AJ179） |
| [vamyane/MousePower](https://github.com/vamyane/MousePower) | MIT | DAREU 变体（feature `0x08` → input `0x09`） |
| [qu1ncky/BatteryTray](https://github.com/qu1ncky/BatteryTray) | MIT | Xenta 型号表（X8 SE `02`、X8 Plus `06`、X8 Pro `08`……）、有线 PID 以及 `FA65` 接收器的 `FF00:0001` 集合 |
| [MoFeng2223/BrimDeck](https://github.com/MoFeng2223/BrimDeck) | Apache-2.0 | `1D57:FA62` 接收器和 Attack Shark 型号表 |
| [LaRataRene/rescue-whale](https://github.com/LaRataRene/rescue-whale) | MIT | Attack Shark X8 Ultra 的 Compx 协议（`3554:FB43`/`FB44`） |
| [ferloom](https://github.com/ferloom/Wireless-Device-Battery-Monitor) 和 [krisgfx9](https://github.com/krisgfx9/Wireless-Device-Battery-Monitor) Wireless-Device-Battery-Monitor | GPL-3.0（仅事实） | 测试中使用的 X8 Pro 和 X8 SE 真实数据帧 |
| [flozz/rivalcfg](https://github.com/flozz/rivalcfg) | WTFPL | SteelSeries 的 `0x92`/`0xD2` 和 `AA 01` 电量命令及其 PID |
| [3F3Feng/trafficmonitor-mousemonitor](https://github.com/3F3Feng/trafficmonitor-mousemonitor) | MIT | SteelSeries 的 `0xFFC0` 集合和电量解码 |
| [okms/haste-control](https://github.com/okms/haste-control) | MIT | HyperX Pulsefire Haste Wireless 协议（`0x51` 心跳），已在 macOS 上验证 |
| [werquess/ajazz-aj139-macos](https://github.com/werquess/ajazz-aj139-macos) | MIT | AJAZZ AJ139 V2 MC 协议（`PROTOCOL.md`，`0x30` 命令） |
| [OpenMouse-Project/mouse-protocol](https://github.com/OpenMouse-Project/mouse-protocol) | AGPL-3.0（仅事实） | AJAZZ AJ200 / AJ200P 接收器的 `0B 13` 读取 |
| [ferloom/Wireless-Device-Battery-Monitor](https://github.com/ferloom/Wireless-Device-Battery-Monitor) | GPL-3.0（仅事实） | Compx 接收器的 PID 和名称（VGN、ATK、HATOR、Scyrox……）、Darmoshark M3 PRO、Ninjutso Ten / Sora V2、AJ179 V2 MAX（校验和与连接状态）、Hitscan、HyperX |
| [mohammed-just/attack-shark-r6-cli](https://github.com/mohammed-just/attack-shark-r6-cli) | GPL-2.0（仅事实） | Attack Shark R6 / R8 / R5 / M5 Ultra 的 Sinowealth 查询 |
| [santeri3700/hyperx_pulsefire_dart_reverse_engineering](https://github.com/santeri3700/hyperx_pulsefire_dart_reverse_engineering) | CC0-1.0 | HyperX Pulsefire Dart 电量查询 |
| [seerge/g-helper](https://github.com/seerge/g-helper) | GPL-3.0（仅事实） | ASUS ROG / TUF 鼠标的 `12 07` 命令 |
| [HeyOkay/HaloBattery](https://github.com/HeyOkay/HaloBattery) | MIT | 协议说明和硬件确认：HyperX Haste 2、Glorious、LAMZU、Pulsar/VXE/ATK/VGN/Zaopin/Teevolution、Ninjutso Sora V3、Darmoshark、SteelSeries、WLmouse、G-Wolves、Endgame Gear、DAREU、Fantech、VAXEE、ZOWIE、Finalmouse、Keychron、Logitech 接收器、Pulsar 型号表（customer id 87）、Pulsar X2 V3、Attack Shark R5/R6/R8/M5 Ultra、ASUS、Cooler Master、CHERRY、Machenike 和 MSI（每个来源都注明了原始出处） |
| [sizzlins/vxe-mouse-battery](https://github.com/sizzlins/vxe-mouse-battery) | MIT | 16 字节 Compx 数据包（report `0x08`）及其校验和，已在 VXE R1 PRO 上验证 |
| [Ryu-CZ/hid-glorious-battery](https://github.com/Ryu-CZ/hid-glorious-battery) 和 [korkje/mxw](https://github.com/korkje/mxw) | GPL-2.0 / — | Glorious（Sinowealth）的 `00 00 02 02 00 83` 查询 |
| [ayasaki-exs/darmoshark-battery](https://github.com/ayasaki-exs/darmoshark-battery) | GPL-2.0 | Darmoshark（Nordic）的电量查询和响应格式 |
| [LennardKittner/HyperHeadset](https://github.com/LennardKittner/HyperHeadset) | MIT | HyperX Cloud Flight、Cloud II、Cloud Alpha 和 Cloud III S Wireless 耳机的电量与充电查询，以及 Cloud Flight 的电压表 |
| [kondinskis/hyperx-cloud-flight](https://github.com/kondinskis/hyperx-cloud-flight) 和 [srn/hyperx-cloud-flight-wireless](https://github.com/srn/hyperx-cloud-flight-wireless) | MIT | HyperX Cloud Flight Wireless 的电量报告（`21 FF 05`，毫伏） |
| [Sapd/HeadsetControl](https://github.com/Sapd/HeadsetControl) | GPL-3.0（仅事实） | HyperX 耳机协议的交叉核对；Logitech G 耳机的 PID 和电压曲线 |

> [!IMPORTANT]
> 本项目与 AJAZZ、Attack Shark、Logitech、Razer、SteelSeries、HyperX、Glorious、Pulsar、LAMZU、VXE、ATK、VGN、Zaopin、Teevolution、Ninjutso、Darmoshark、WLmouse、G-Wolves、Endgame Gear、DAREU、Fantech、Redragon、VAXEE、BenQ ZOWIE、Finalmouse、Keychron、Corsair、MCHOSE、Rapoo 或 Apple **均无关联，也未获得其认可**。文中提及的商标归各自所有者所有。

## 💖 支持本项目

Cheddar **免费且开源**，并将一直如此。它的诞生是因为我想在 Mac 上看到鼠标电量，而当时没有类似的工具。如果它对你也有帮助，可以通过以下方式支持（大多不需要花钱）：

- ⭐ **给仓库点个 Star**：帮助其他 Mac 用户找到它。
- 🖱️ 即使暂不支持，也请用 `--list` **报告你的鼠标**。每份报告都让新驱动更近一步。
- 🧪 **试用实验性驱动**，告诉我们读数是否与官方一致。
- 🌍 **改进翻译**或添加新语言。
- 🛠️ **贡献驱动**或改进（[如何开始](CONTRIBUTING.zh-CN.md)）。
- 📣 在你的鼠标或 Mac 社区中**分享**它。

如果你愿意请我喝杯咖啡，非常感谢！这能帮助购买其他品牌的鼠标进行测试和适配：

<p align="center">
  <a href="https://ko-fi.com/wachitugo"><img src="https://ko-fi.com/img/githubbutton_sm.svg" alt="在 Ko-fi 上请我喝咖啡"></a>
</p>

## 许可证

[MIT](LICENSE) © 2026 Wachitugo
