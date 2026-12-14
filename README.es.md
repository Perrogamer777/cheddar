<div align="center">

[English](README.md) | **Español** | [Português](README.pt-BR.md) | [简体中文](README.zh-CN.md)

<img src="docs/images/app-icon.png" width="128" alt="Ícono de Cheddar">

# Cheddar

**La batería y configuración de tu mouse gaming, en la barra de menú de macOS.**

Multimarca, nativa y sin drivers del fabricante.

[![macOS 13+](https://img.shields.io/badge/macOS-13%2B-000000?logo=apple&logoColor=white)](#requisitos)
[![Swift](https://img.shields.io/badge/Swift-5.9%2B-F05138?logo=swift&logoColor=white)](https://swift.org)
[![Licencia: MIT](https://img.shields.io/badge/licencia-MIT-blue)](LICENSE)
[![Sin dependencias](https://img.shields.io/badge/dependencias-0-brightgreen)](#cómo-funciona)
[![Build](https://github.com/Wachitugo/cheddar/actions/workflows/build.yml/badge.svg)](https://github.com/Wachitugo/cheddar/actions/workflows/build.yml)
[![Windows beta](https://github.com/Wachitugo/cheddar/actions/workflows/windows.yml/badge.svg)](https://github.com/Wachitugo/cheddar/actions/workflows/windows.yml)

### Descargar

<a href="https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar.dmg"><img src="https://img.shields.io/badge/Descargar_para_macOS-.dmg-FFB020?style=for-the-badge&logo=apple&logoColor=white" alt="Descargar para macOS (.dmg)"></a>
<a href="https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-Setup.exe"><img src="https://img.shields.io/badge/Descargar_para_Windows_(beta)-instalador_.exe-0078D4?style=for-the-badge&logo=windows&logoColor=white" alt="Descargar para Windows (beta) — instalador"></a>

<sub>macOS 13 o posterior (Apple Silicon e Intel) · Windows 10/11 <b>beta</b> (instalador x64 · <a href="https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-Setup-arm64.exe">instalador ARM64</a> · <a href="https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-Windows.zip">.zip portable</a>) · <a href="#instalación">Cómo instalar</a> · <a href="https://github.com/Wachitugo/cheddar/releases">Todas las versiones</a></sub>

<img src="docs/images/menu-preview.png" width="420" alt="Menú de Cheddar con varios mouses">

<sub>Vista generada con <code>make previews</code> usando datos de ejemplo.</sub>

</div>

---

Los fabricantes de mouses gaming (AJAZZ, Attack Shark, Razer…) casi nunca publican su software para Mac, y macOS no muestra la batería de los mouses con receptor 2.4 GHz. **Cheddar** 🧀 habla directamente con el receptor por HID y te muestra el porcentaje en la barra de menú, sin instalar drivers ni procesos en segundo plano del fabricante.

## Tabla de contenidos

- [Características](#características)
- [Compatibilidad](#compatibilidad)
- [Plataformas](#plataformas)
- [Windows (beta)](#windows-beta)
- [Instalación](#instalación)
- [Uso](#uso)
- [Ventana principal](#ventana-principal)
- [Animación de inicio](#animación-de-inicio)
- [Preferencias](#preferencias)
- [Idiomas](#idiomas)
- [Actualizaciones](#actualizaciones)
- [Medir DPI](#medir-dpi)
- [Uso por terminal](#uso-por-terminal)
- [Ajustes por software](#ajustes-por-software)
- [Configuración del mouse por hardware (en desarrollo)](#configuración-del-mouse-por-hardware-en-desarrollo)
- [Cómo funciona](#cómo-funciona)
- [Solución de problemas](#solución-de-problemas)
- [Estructura del proyecto](#estructura-del-proyecto)
- [Roadmap](#roadmap)
- [Contribuir](#contribuir)
- [Testers de la comunidad](#testers-de-la-comunidad)
- [Créditos](#créditos)
- [💖 Apoya el proyecto](#-apoya-el-proyecto)
- [Licencia](#licencia)

## Características

- 🖱️ **Multimarca**: un driver por familia de receptor (AJAZZ, SteelSeries, HyperX, Glorious, Pulsar, VXE/ATK, LAMZU, Attack Shark, Logitech, Razer, Ninjutso, Darmoshark y mouses Bluetooth).
- ⌨️ **También teclados**: teclados Bluetooth (Keychron, MX Keys, Magic Keyboard, NuPhy, Lofree…) y teclados que informan la batería con los usos estándar de HID, agrupados aparte de los mouses y con su propio umbral de batería baja si quieres. Solo lectura, como todo lo demás ([detalles](#teclados)).
- 🎧 **También audífonos** (macOS): audífonos inalámbricos HyperX (Cloud Flight, Cloud II, Cloud Alpha y Cloud III S Wireless) y Logitech G (G733, G933, G935, G533, PRO, PRO X y PRO X 2), con ícono de audífonos y su propio grupo. Solo lectura, como todo lo demás ([detalles](#audífonos)).
- 📊 **Varios mouses a la vez**: una tarjeta por dispositivo con nivel, estado de carga y hora de la última lectura.
- 🎯 **Ícono propio en la barra**: un mouse que se llena según la carga, para que no se confunda con la batería de tu Mac. Se pone rojo cuando queda poca.
- 🔔 **Aviso de batería baja** con umbral configurable (una notificación por mouse, sin spam).
- 🎉 **Aviso de actualizaciones**: te avisa en el menú cuando sale una versión nueva, con sus novedades y un botón para descargarla.
- 🔌 **Conexión en caliente**: detecta al instante cuando conectas o desconectas un receptor.
- 😴 **Mouse en reposo**: conserva la última lectura y la muestra atenuada.
- 📏 **Medir DPI**: calcula el DPI real de tu sensor con una regla, sin drivers del fabricante ([cómo funciona](#medir-dpi)).
- 🔒 **Solo lectura y sin permisos especiales**: leer la batería no pide *Monitoreo de entrada* ni contraseña de administrador, y la app solo se conecta a `api.github.com` para buscar actualizaciones (se puede desactivar). No envía datos tuyos ni de tu mouse. Las mediciones y los ajustes de botones y scroll piden permiso solo cuando los usas.
- 🌍 **En tu idioma**: English, Español, Português (Brasil) y 简体中文, según el sistema o elegido en Preferencias ([detalles](#idiomas)).
- 🪶 **Liviana**: Swift nativo (AppKit + SwiftUI), binario universal (Apple Silicon + Intel) y cero dependencias.
- ⌨️ **Modo terminal** (`--print`, `--list`) para diagnosticar y reportar mouses nuevos.
- 🎛️ **Ajustes por software para cualquier mouse**: desactivar la aceleración, sensibilidad, botones laterales (Atrás/Adelante, Mission Control, atajos…), invertir el scroll solo en el mouse y scroll lineal ([detalles](#ajustes-por-software)).
- 📈 **Medir polling rate**: reports por segundo reales de tu mouse.
- ⚙️ **Lista para configurar el hardware**: la arquitectura para DPI por etapas, polling rate y botones en la memoria del mouse ya está, y se irá habilitando por modelo a medida que se verifiquen los protocolos.

<p align="center"><img src="docs/images/statusbar-preview.png" width="420" alt="Estilos del ícono en la barra de menú"></p>

## Compatibilidad

| Estado | Significado |
|:--:|---|
| ✅ | **Verificado**: probado en hardware real |
| 🧪 | **Experimental**: implementado a partir de documentación de otros proyectos, sin probar en hardware. [¡Ayúdanos a verificarlo!](#ayuda-a-verificar-tu-mouse) |
| 🔜 | **Planificado**: buscamos contribuciones |

| Marca | Modelos / receptor | VID:PID | Estado | Fuente |
|---|---|---|:--:|---|
| **AJAZZ** | AJ159 Pro con receptor "AJAZZ 2.4G 8K" ¹ | `3151:402D` | ✅ | ajazz-control-center, BatteryTray |
| AJAZZ | AJ159 APEX (base 8K) y otros receptores "8K" de SONiX | `3151:5007`, `3151:*` con "8K" | 🧪 | BatteryTray (receptores Rongyuan) |
| AJAZZ | AJ159 con receptor Compx (inalámbrico / cable) | `248A:5B2F`, `248A:5B2E` | 🧪 | aj159-battery-plasmoid |
| AJAZZ | AJ159P / AJ159 Pro y AJ179 V2 MAX con chip XCTECH (receptor y cable) | `249A:5C2F`; cable `248A:5C2E`, `248A:5D2E` | 🧪 | Ajazz-AJ159P-Linux, HaloBattery, Wireless-Device-Battery-Monitor (hechos) |
| AJAZZ | AJ139 V2 MC (receptor / cable) | `A8A5:2255`, `A8A4:2255` | 🧪 | ajazz-aj139-macos |
| AJAZZ | AJ200 / AJ200P "NL AI" (receptores) | `363C:ED00`, `ED05`, `ED08`, `ED0A`, `ED0C`, `ED1C`, `ED1E`, `ED26`, `FC08`, `FC0A`, `FC0C`, `FC1C`, `FC1E`, `FC26` | 🧪 | OpenMouse mouse-protocol (hechos) |
| AJAZZ | AJ199 4K, AJ179 V2 (receptor Compx) | `3554:F567`, `F514` | 🧪 | Wireless-Device-Battery-Monitor (hechos) |
| Rongyuan / ROYUAN | Receptores 2.4G de la familia Rongyuan (Akko, MonsGeek, Epomaker, Dareu, Attack Shark R3…) ² | 88 PIDs de `3151`, `0C45`, `05AC`… | 🧪 | BatteryTray |
| **Attack Shark** | X11, X3, X6, R1, V3 Pro, V6, G3 (receptor Xenta; también por cable) | `1D57:FA60`, `FA62`, `FA65`; cable `FA55`, `2155` | 🧪 | Attack-Shark-Battery-KDE, attackshark-battery-windows, BatteryTray |
| Attack Shark | **Serie X8**: X8 SE, X8 Pro (receptor Xenta / 8K; X8 Pro por cable) | `1D57:FA60`, `FA62`, `FA65`; cable `1D57:2126` | 🧪 | BatteryTray, BrimDeck, Wireless-Device-Battery-Monitor (frames) |
| Attack Shark | **X8 Plus** (receptor Xenta, código de modelo `06`) | `1D57:FA60` | ✅ | verificado por [@FCollante](https://github.com/FCollante) ([#1](https://github.com/Wachitugo/cheddar/issues/1)) |
| Attack Shark | **X8 Ultra / R11 Ultra** (receptor Compx 8K compartido / cable) | `3554:FB44`, `3554:FB43` | 🧪 | rescue-whale, HaloBattery |
| Attack Shark | R5 Ultra, R6, R8, M5 Ultra (Sinowealth) | `373E:0046`, `0047`, `0021`, `0022`, `003A`, `003B`, `0050`, `0051` | 🧪 | HaloBattery, attack-shark-r6-cli (hechos) |
| **Logitech** | Receptores Lightspeed (`C539`, `C53A`, `C53D`, `C53F`, `C541`, `C545`, `C547`, `C54D`), Unifying (`C52B`, `C532`), Nano (`C52F`, `C534`, `C531`…), Bolt (`C548`) y PRO X3 (`C54F`, `C0A9`): G Pro X Superlight 1/2, G502 X, G305, G703/G903, MX Master 3/3S, MX Anywhere… | `046D:*` | 🧪 | Solaar (hechos), HaloBattery |
| Logitech | **Audífonos G** (dongle USB, HID++): G733 (`0AB5`, `0AFE`, `0B1F`), G933 (`0A5B`), G935 (`0A87`), G533 (`0A66`), G PRO (`0AA7`), G PRO X (`0AAA`, `0ABA`), G PRO X 2 (`0AFB`, `0AFC`) | `046D:*` (colección `FF43:0202`) | 🧪 | HeadsetControl (hechos), Solaar (hechos) |
| **Razer** | Viper V2/V3 Pro, DeathAdder V3 Pro/HyperSpeed, Basilisk V3 Pro/X HyperSpeed, Orochi V2, Naga V2 Pro, Cobra Pro, dongles HyperSpeed… (report de 90 bytes) | `1532:*` | 🧪 | openrazer (hechos) |
| **SteelSeries** | Aerox 3 / 5 / 9 Wireless, Prime (Mini) Wireless | `1038:1838`, `183A`, `1878`, `187A`, `1852`, `1854`, `185C`, `185E`, `1860`, `1862`, `1858`, `185A`, `1874`, `1876`, `1840`, `1842`, `1848`, `184A` | 🧪 | rivalcfg, HaloBattery |
| SteelSeries | Rival 3 Wireless (Gen 1 y 2), Rival 650 Wireless | `1038:1830`, `1872`, `1726`, `172B` | 🧪 | rivalcfg |
| **HyperX** | Pulsefire Haste Wireless (receptor / cable) | `03F0:028E`, `03F0:048E` | 🧪 | haste-control |
| HyperX | Pulsefire Haste 2 Wireless, Haste 2 Mini, Haste 2 Core Wireless, Pulsefire Saga Pro | `03F0:0D97`, `0F98`, `0DA0`, `0AB5`, `06BF` | 🧪 | HaloBattery, ngenuity-linux-cli |
| HyperX | Pulsefire Dart (receptor) | `0951:16E1` | 🧪 | hyperx_pulsefire_dart_reverse_engineering |
| HyperX | Audífonos **Cloud Flight Wireless** | `0951:1723` | ✅ | verificado por [@Perrogamer777](https://github.com/Perrogamer777) |
| HyperX | Audífonos Cloud Flight Wireless (otro PID) | `0951:16C4` | 🧪 | HyperHeadset, hyperx-cloud-flight, hyperx-cloud-flight-wireless, HeadsetControl (hechos) |
| HyperX | Audífonos Cloud II Wireless (versión HP) | `03F0:0696`, `03F0:018B` | 🧪 | HyperHeadset, HeadsetControl (hechos) |
| HyperX | Audífonos Cloud Alpha Wireless | `03F0:098D` | 🧪 | HyperHeadset, HeadsetControl (hechos) |
| HyperX | Audífonos Cloud III S Wireless | `03F0:02CC` | 🧪 | HyperHeadset, HeadsetControl (hechos) |
| **Glorious** | Model O, O-, D y D- Wireless (receptor y cable) | `258A:2022`, `2024`, `2023`, `2025`, `2011`, `2013`, `2012`, `2014` | 🧪 | HaloBattery, mxw |
| Glorious | Serie 2: Model O 2 Wireless, Model O PRO Wireless, Model D 2 PRO | `258A:2033`, `2027`, `2034`, `2036`, `201A` | 🧪 | GloriousBatteryMonitor-Go, Wireless-Device-Battery-Monitor (hechos) |
| **WLmouse** | Beast X, Beast X Max, Beast X Mini Pro | `36A7:A887`, `A880`, `A881`, `A868` | 🧪 | mouse-battery-tray vía HaloBattery |
| **G-Wolves** | Receptor 8K compartido; HTS Plus, Lycan, HTXU, Fenrir Pro/Asym, HTX Mini, WARG, HTM Plus, HSK Pro 2.0 | `33E4:3854` y PIDs de cada modelo | 🧪 | mouse.xyz vía HaloBattery |
| **Endgame Gear** | XM2we | `3367:1961` | 🧪 | xm2we-linux vía HaloBattery |
| **DAREU** | A950 (receptor Compx) | `260D:1074`, `1084` | 🧪 | MousePower vía HaloBattery |
| **Fantech** / Redragon | Helios Go XD5 (cable / receptor), Redragon Invader Pro | `25A7:FA7B`, `FA7C`, `FA7E` | 🧪 | xd5-go-web vía HaloBattery |
| **VAXEE** | XE-S, E1 y otros inalámbricos (receptores VXD) | `3057:*` (página `FF05`) | 🧪 | VAXEE web driver vía HaloBattery |
| **ZOWIE** | EC-CW (receptor / cable), U2, serie DW | `04A5:8006`, `8005`, `8008`, `800A` | 🧪 | zowie-battery-tray vía HaloBattery |
| **Finalmouse** | UltralightX (dongle) | `361D:0100` | 🧪 | XPanel vía HaloBattery |
| **Keychron** | M5, receptores Ultra-Link 8K y Link-KM | `3434:D048`, `D028`, `D026` | 🧪 | keychron-battery-dkms vía HaloBattery |
| **Pulsar** | X2 V2 / X2H / Xlite V3, X2 CrazyLight, X2N CrazyLight, TenZ, 8K Dongle Gen.2 / 8K Link (el modelo detrás del receptor se lee del mouse: ~40 modelos XS-1) | `3710:5406`, `5501`, `5504`, `3414`, `3415`, `3510`, `3554:F507`, `F508`, `F509` | 🧪 | vxe-mouse-battery, HaloBattery |
| Pulsar | X2 V3 Mini (SONiX, receptor 8K / cable) | `3710:5403`, `3402` | 🧪 | pulsar-x3-python vía HaloBattery |
| **VXE / ATK** | VXE R1 Pro / Pro Max / SE+, VXE MAD R, ATK X1 Pro / Ultimate, ATK Fire X 8K, A9 Ultimate / SE / Air+, Dragonfly A9 NB Ultra, U2 Ultra | `3554:F58A`, `F58C`, `F58E`, `F58F`, `373B:1272`, `1273`, `1085`, `104D`, `1040`, `103F`, `101A`, `1286`, `101B`, `1278`, `111A`, `11B6`, `11D9`, `10C9`, `1279`, `11F4` | 🧪 | vxe-mouse-battery, HaloBattery, Wireless-Device-Battery-Monitor (hechos) |
| **LAMZU** | Atlantis V2, Atlantis / Thorn (4K) (receptor Compx) | `3554:F50D`, `F50F`, `F510` | 🧪 | HaloBattery |
| LAMZU | Maya X (8K dongle / cable) | `373E:001E`, `001C` | 🧪 | HaloBattery |
| **VGN** | Dragonfly 4K, F1 / F1 SE, F2 Pro Max / Ultra+ / Master, Y2 Ultra / Master / Pro Max, UFO Pro / Ultra | `3554:F505`, `F506`, `F503`, `FB50`, `F50B`, `FB3E`, `FB49`, `FB4A`, `FB4B`, `FB52`, `FB54`, `FB56`, `FB58` | 🧪 | HaloBattery, Wireless-Device-Battery-Monitor (hechos) |
| VGN | Dragonfly F2 MasterGT / Turbo / Turbo+, 3 Mini SE+, 3 MasterGT, Y2 V2 MasterGT, F1 V2 SE+ | `391D:102D`, `1039`, `1A05`, `1A1A`, `1A2F`, `1A30`, `1A31`, `1A32` | 🧪 | Wireless-Device-Battery-Monitor (hechos) |
| VGN | Dragonfly 3 Pro (protocolo AJ139) | `391D:1A03` | 🧪 | Wireless-Device-Battery-Monitor (hechos) |
| **Zaopin** | Z2 4K, Z2 (1K) | `3554:F527`, `F526`, `F524` | 🧪 | HaloBattery |
| **Teevolution** | Terra Pro | `3554:F523`, `F520` | 🧪 | HaloBattery |
| **HATOR** | Quasar 3 PRO / Ultra / Ultima / 3WL / 3UL, Pulsar 3 Ultra / PRO | `379A:3328`, `0CEC`, `3319`, `0CF0`, `3308`, `3901`, `3904` | 🧪 | Wireless-Device-Battery-Monitor (hechos) |
| **Redragon** | M991 / K1NG Max, M916 Pro / M913 (receptor Compx) | `3554:F5D5`, `F55D`, `F55E` | 🧪 | HaloBattery |
| **Corsair** | Sabre v2 Pro Ultralight / MG (receptor Compx) | `1B1C:2B2A`, `2B34` | 🧪 | HaloBattery, Wireless-Device-Battery-Monitor (hechos) |
| **Hitscan** | Hyperlight (receptor 8K, 2.4 GHz y cable; X y N por cable) | `3770:0300`, `0200`, `0100`, `0136`, `0194` | 🧪 | HaloBattery, Wireless-Device-Battery-Monitor (hechos) |
| Otras marcas Compx | Scyrox V6 / V8, Cougar Revenger Pro (4K), Kysona M600, Pwnage Symm 3, CHERRY XTRFY, ENDORFY LIV (Plus), HECATE (cable), Dark Project, GravaStar Mercury, Kreo Anzu, Lofree Hypace, Ardor Gaming, Force One, IO Aurora, Red Square Kiro, DELUX, Akko, MpandaMouse, Monka | `3554:F5F7`, `F5F6`, `F5DF`, `F5DE`, `F5DC`, `F57C`, `F57D`, `3662:2012`, `046A:0330`, `3299:00A7`, `3738:00B0`, `35BB:D3FA`, `D3FC`, `D3FD` y otros `3554:*` | 🧪 | Wireless-Device-Battery-Monitor (hechos), HaloBattery |
| Otros receptores Compx | Cualquier mouse de `3554` / `373B` / `3710` / `391D` / `379A` con la colección `FF02:0002` de 16–17 bytes (se excluyen teclados AULA / `3554:FA09`) | `3554:*`, `373B:*`, `3710:*`, `391D:*`, `379A:*` | 🧪 genérico | vxe-mouse-battery |
| **Ninjutso** | Sora V3, Ten / Ten Air | `093A:EB02`, `E010`, `EB01`, `E020` | 🧪 | HaloBattery, ninjutso-battery-tray |
| Ninjutso | Sora V2; **Sprime** PM1 (mismo protocolo) | `1915:AE1C`, `AE11`; `1915:AC1C`, `AD8C`, `AC11`, `AC12`, `AC13` | 🧪 | NinjaForce web app, Sora_tray, Wireless-Device-Battery-Monitor (hechos) |
| **Darmoshark** | N5, M3 PRO y otros con receptor "1K NRF Receiver" | `1915:0723`, `0725`, `0734`; cable `073C`, `072D` | 🧪 | darmoshark-battery, Wireless-Device-Battery-Monitor (hechos) |
| **ASUS** | ROG Gladius III (Wireless / Aimpoint / Eva 2), Chakram (X), Harpe Ace Aim Lab, Keris Wireless (Aimpoint / EVA), Spatha X, Pugio II, Strix Impact II Wireless, TUF M4 Wireless, TX Gaming Mouse (Mini) | `0B05:1A72`, `1A70`, `1B0C`, `1B0A`, `197F`, `197D`, `1A1A`, `1A18`, `1A94`, `1A92`, `1A68`, `1A66`, `1979`, `1977`, `19F4`, `1A8D`, `1AF5`, `1AF3`, `1C5A`, `1C57`, `1C56`, `18E5`, `18E3`, `1960`, `195E`, `1A59`, `1A57`, `1908`, `1906`, `1949`, `1947` | 🧪 | G-Helper (hechos) vía HaloBattery |
| **Cooler Master** | MM712, MM731 (receptor compartido / cable) | `2516:01B7`, `0169`, `0167` | 🧪 | coolermaster-usb-protocol, MM731-Controller vía HaloBattery |
| **CHERRY** | MX 3.0S Wireless (receptor / cable) | `046A:00EA`, `00E3` | 🧪 | BatteryWatch vía HaloBattery |
| **Machenike** | L7 Arctic / L7 Mix (receptor / cable) | `248A:FF4C`, `FF4E` | 🧪 | app oficial L7 Mix vía HaloBattery |
| **MSI** | VERSA PRO Wireless, VERSA 300 Elite Wireless, Clutch GM31 Lightweight Wireless | `0DB0:1FC6`, `9E22`, `0D3C`, `0D3B` | 🧪 | HaloBattery |
| **Bluetooth** | Mouses **y teclados** que el sistema ya reconoce: Magic Mouse/Keyboard, Keychron, MX Keys, NuPhy, Lofree… (macOS `BatteryPercent`, Windows `DEVPKEY_Bluetooth_Battery`) | — | ✅ mecanismo nativo de macOS · 🧪 Windows | — |
| **Batería HID estándar** | Cualquier mouse o teclado que informe Battery Strength (`0x06:0x20`) o Battery System (`0x85`) | cualquiera | 🧪 genérico, solo lectura (solo `GET_REPORT`) | USB HID Usage Tables |
| Keychron | Receptor **Link** (teclados): reconocido, batería aún no soportada: [ayuda en #2](https://github.com/Wachitugo/cheddar/issues/2) | `3434:D031` | 🔜 | — |
| Corsair | Dark Core RGB Pro SE, M65 RGB Ultra Wireless, M75 Wireless (protocolo "bragi") | `1B1C:1B7F`, `1BA6`, `1BB5`, `1BDC` | 🔜 | ckb-next / OpenLinkHub vía HaloBattery |
| **MCHOSE** | L7 / M7 / A7 / K7 (bytes invertidos), G7 | `5253:*`, `A8A5:2255` | 🔜 | mchose-linux vía HaloBattery |
| **Rapoo** | VT7, VT9 Pro (reportes pasivos) | `24AE:1413`, `4613`, `185A` | 🔜 | RAPOO HUB vía HaloBattery |
| **G-Wolves** (protocolo antiguo) | VUK, HT-S2, Fenrir Max, HTS Ultra, HTR, HSK Pro/Plus/Lite, ACE… | `33E4:*` | 🔜 | mouse.xyz vía HaloBattery |
| Darmoshark (chip Telink `248A:FF**`), Darmoshark / Orbital Pathfinder V1 (`1915:0746`, `0747`), LAMZU Tachi (`37B0:000C`), Roccat / Turtle Beach | — | — | 🔜 | hay protocolos documentados, faltan pruebas y PIDs confirmados |
| AJAZZ AJ139P V3 MAX (`A8A5:2266`), HyperX Pulsefire Haste 2 Pro 4K, MSI Clutch GM41 (`0DB0:0D4C`, `0D4B`, reports pasivos), ASUS ROG OMNI / Harpe II, Mad Catz, Sharkoon, Marvo, Vaxee por PID | — | — | 🔜 | petición no confirmada en hardware o sin protocolo público |

¹ El receptor `3151:402D` también lo usan el **AJ179 Pro** y el **Attack Shark R3**. Cheddar lo distingue por el nombre del producto: "AJAZZ 2.4G 8K" se muestra como AJ159 Pro y "2.4G Wireless Mouse" como Attack Shark R3. El modelo exacto (AJ159 Pro vs AJ179 Pro) solo se puede leer con una consulta de ID que el mouse responde estando despierto; todavía no está implementada.

² Solo se consulta la colección `FFFF:0002` de los receptores de mouse; se excluyen los receptores de teclado conocidos.

> [!NOTE]
> Los drivers experimentales vienen activados. Si alguno te da problemas, puedes desactivarlos en **Preferencias → Dispositivos**.

### Teclados

Cheddar muestra los teclados junto a los mouses (desde la 1.4.0), con ícono de teclado y un grupo **Teclados** en **Dispositivos**. Lee:

- **Teclados Bluetooth**: la batería que macOS o Windows ya conocen (la del menú de Bluetooth), sin enviarle nada al teclado.
- **Teclados con la batería HID estándar** (Battery Strength / Battery System), solo con `GET_REPORT`.
- **Keychron 2.4 GHz** (receptor Link `3434:D031`): se reconoce, pero su batería usa un protocolo propio de Keychron y aún no está soportada. Si tienes uno, comparte `Cheddar --list --verbose` en [#2](https://github.com/Wachitugo/cheddar/issues/2).

Cada dispositivo puede tener su propio umbral de batería baja (*Configurar… → Batería* en macOS, *Configuración de dispositivos → Aviso de batería baja por dispositivo* en Windows). Cheddar nunca cambia la configuración de un teclado.

### Audífonos

Cheddar muestra los audífonos inalámbricos junto a los mouses y teclados (por ahora solo en macOS), con ícono de audífonos y un grupo **Audífonos** en **Dispositivos**. Como los teclados, son **solo lectura**: Cheddar solo consulta la batería y el estado de carga y nunca cambia su configuración, por eso **Configurar…** solo tiene la pestaña **Batería** (con su propio umbral de batería baja).

- **HyperX Cloud II, Cloud Alpha y Cloud III S Wireless** (🧪): los audífonos informan su porcentaje y si están cargando.
- **HyperX Cloud Flight Wireless**: los audífonos informan el **voltaje** de la batería, que Cheddar convierte en porcentaje. No indican si están cargando, así que Cheddar lo detecta por el voltaje, 5–10 s después de enchufar el cable. Mientras cargan, el voltaje es el del cargador y no dice el nivel, así que se muestra el **último nivel leído antes de cargar** (o `--` si aún no hay ninguno).
- **Logitech G733, G933, G935, G533, G PRO, PRO X y PRO X 2** (🧪, dongle USB): los audífonos informan el voltaje de la batería y si están cargando por HID++; Cheddar convierte el voltaje en porcentaje con una curva para cada familia de modelos.

### Ayuda a verificar tu mouse

¿Tienes uno de los mouses 🧪? Ejecuta `--print` (ver [Uso por terminal](#uso-por-terminal)) y abre un [issue de dispositivo](https://github.com/Wachitugo/cheddar/issues/new?template=new_device.yml) con el resultado. Si la lectura coincide con la del software oficial, el driver pasa a ✅.

## Plataformas

| Plataforma | Estado | Descarga | Notas |
|---|---|---|---|
| **macOS 13+** (Apple Silicon e Intel) | ✅ Estable | [`Cheddar.dmg`](https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar.dmg) | Barra de menú y ventana principal, ajustes por software, Medir DPI/polling |
| **Windows 10/11** (x64 y ARM64) | 🧪 Beta, sin probar en hardware | [`Cheddar-Setup.exe`](https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-Setup.exe) (instalador) · [`.zip` portable](https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-Windows.zip) | Bandeja del sistema, mismos drivers, Medir DPI/polling, [detalles](windows/README.md) |

## Windows (beta)

Cheddar también tiene una versión para **Windows**: una aplicación con ventana propia e ícono en la bandeja del sistema con la batería de tus mouses, los **mismos drivers** que macOS (solo lectura), aviso de batería baja, Medir DPI y polling rate con Raw Input, inicio con Windows, aviso de actualizaciones, los mismos cuatro idiomas y un modo terminal (`Cheddar.exe --print | more`, `--list`).

<p align="center"><img src="docs/images/windows-main.png" width="720" alt="Cheddar para Windows: la sección Dispositivos con una tarjeta por mouse"></p>

La ventana tiene una barra lateral con **Dispositivos** (una tarjeta por mouse con su batería, una barra de nivel que se pone roja cuando está baja, si está cargando y la última lectura), **Herramientas** (Medir DPI y polling rate), **Configuración de dispositivos** (ajustes de hardware y cómo ayudar a habilitarlos), **Preferencias** y **Acerca de**. Sigue el tema claro/oscuro de Windows y recuerda su tamaño y posición. Al cerrarla, Cheddar sigue en la bandeja (haz clic en el ícono para volver a abrirla) o se cierra, como prefieras; cuando se inicia con Windows queda solo en la bandeja.

**Siempre a la vista:** la batería aparece en el botón de Cheddar en la barra de tareas (barra de color + globo con el número) y en el ícono de la bandeja. Si Windows esconde el ícono detrás de **^**, Cheddar te muestra cómo fijarlo. También hay un widget experimental dibujado sobre la barra de tareas (Preferencias → Barra de tareas).

<p align="center"><img src="docs/images/windows-taskbar.png" width="720" alt="El widget experimental de batería junto al área de notificaciones, del mismo tamaño que el reloj"></p>

1. Descarga el instalador: [`Cheddar-Setup.exe`](https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-Setup.exe) (x64) o [`Cheddar-Setup-arm64.exe`](https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-Setup-arm64.exe) (Windows en ARM).
2. Ábrelo. Si aparece **"Windows protegió su PC"** (SmartScreen), haz clic en **Más información → Ejecutar de todas formas**: Cheddar todavía no tiene una firma de pago de Microsoft.
3. Sigue el asistente (English, Español, Português o 简体中文). Se instala **solo para tu usuario, sin permisos de administrador**, en `%LOCALAPPDATA%\Programs\Cheddar`, agrega Cheddar al **menú Inicio** y, si quieres, un acceso directo en el escritorio y el **inicio con Windows**.
4. Cheddar abre su ventana al terminar el instalador. Después, ábrelo desde el **menú Inicio**; su ícono también queda junto al reloj (o en la flecha **^**).

Para actualizar, ejecuta el instalador nuevo: cierra Cheddar y lo reemplaza conservando tus preferencias. Para desinstalar: **Configuración → Aplicaciones → Aplicaciones instaladas → Cheddar → Desinstalar**.

**Versión portable:** si prefieres no instalar nada, descarga [`Cheddar-Windows.zip`](https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-Windows.zip) ([ARM64](https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-Windows-arm64.zip)), descomprímelo y abre `Cheddar.exe`. Es un único `.exe` autocontenido: no instala .NET ni drivers.

> ⚠️ **Beta sin probar en hardware:** compila y pasa sus pruebas en GitHub Actions, pero aún no se ha ejecutado con mouses reales. Si tienes Windows, sigue la [guía para testers](docs/WINDOWS-BETA-TESTING.es.md) (10 min) y cuéntanos cómo te fue. La guía también explica cómo **capturar el protocolo** del programa oficial de tu mouse con Wireshark + USBPcap para que Cheddar aprenda a configurarlo.

Más información técnica: [windows/README.md](windows/README.md).

## Instalación

### Requisitos

- macOS 13 Ventura o posterior
- Mac con Apple Silicon o Intel

### Instalar la app (recomendado)

1. **Descarga [Cheddar.dmg](https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar.dmg)**: siempre es la última versión.
2. Ábrelo y **arrastra Cheddar a la carpeta Aplicaciones**.
3. **La primera vez**, macOS la bloqueará porque Cheddar no está notarizada por Apple (es un proyecto gratuito, sin Developer ID de pago). Para abrirla, elige una de estas opciones:
   - **Clic derecho** (o Control + clic) en Cheddar, en Aplicaciones → **Abrir** → **Abrir**.
   - O ve a **Ajustes del Sistema → Privacidad y seguridad** y pulsa **Abrir igualmente** junto al aviso de Cheddar.
   - O, en la Terminal:

     ```sh
     xattr -dr com.apple.quarantine /Applications/Cheddar.app
     ```

Después aparece el ícono del mouse en la barra de menú. Para que se abra sola, activa **Preferencias → Abrir al iniciar sesión**.

> [!TIP]
> ¿Prefieres un zip? Descarga [Cheddar-macOS.zip](https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-macOS.zip), descomprímelo y mueve la app a Aplicaciones. Los pasos para abrirla la primera vez son los mismos.

### Para desarrolladores: compilar desde el código

Necesitas las Xcode Command Line Tools (`xcode-select --install`). No hace falta Xcode completo.

```sh
git clone https://github.com/Wachitugo/cheddar.git
cd cheddar
make install      # compila, copia a /Applications y la abre
```

| Comando | Qué hace |
|---|---|
| `make build` | Compila `build/Cheddar.app` (universal) |
| `make run` | Compila y abre la app |
| `make test` | Ejecuta las pruebas de los drivers y la verificación de traducciones |
| `make install` / `make uninstall` | Instala en `/Applications` o la quita junto con sus preferencias |
| `make dmg` | Genera `dist/Cheddar.dmg` (con fondo y acceso directo a Aplicaciones) |
| `make dist` | Genera `dist/Cheddar-macOS.zip` |
| `make release` | Genera los dos, con los nombres estables que usan los enlaces de descarga |
| `make icon` / `make previews` | Regenera el ícono y las imágenes del README |

## Uso

Abre la app: se abre la [ventana principal](#ventana-principal), Cheddar aparece en el Dock y en la barra de menú aparece un mouse con el porcentaje. Al hacer clic en ese ícono se despliega un menú compacto con:

- **Una tarjeta por mouse**, con su nivel, si está cargando y cuándo se leyó. El enlace **Configurar…** abre la configuración del mouse en la ventana principal.
- **Abrir Cheddar** (⌘O).
- **Actualizar ahora** (⌘R).
- **Medir DPI…** (⌘D) y **Preferencias…** (⌘,), que abren esas secciones de la ventana principal.
- **Buscar actualizaciones…**
- **Salir de Cheddar** (⌥⌘Q), la única forma de salir de verdad (ver abajo).

La batería se lee al abrir la app, al abrir el menú, al despertar la Mac y cada intervalo que elijas.

## Ventana principal

<p align="center"><img src="docs/images/mac-main.png" width="720" alt="Ventana principal de Cheddar en macOS: la sección Dispositivos con una tarjeta por mouse"></p>

Desde la 1.3.0, Cheddar en macOS también tiene una ventana, igual que la versión de Windows. Su barra lateral tiene:

- **Dispositivos**: una tarjeta grande por mouse con su batería, barra de nivel (naranja cuando va quedando poca, roja bajo el umbral), estado de carga, última lectura, estado **Verificado** o **Experimental** y un botón **Configurar…**.
- **Herramientas**: [Medir DPI](#medir-dpi) y polling rate.
- **Configuración de dispositivos**: los [ajustes por software](#ajustes-por-software) y los ajustes de hardware de cada mouse.
- **Preferencias** y **Acerca de** (versión, actualizaciones, Ko-fi y testers de la comunidad).

La ventana recuerda su tamaño y posición y sigue el modo claro/oscuro. **Cerrarla nunca cierra Cheddar**: sigue leyendo la batería desde la barra de menú. Además, **⌘Q** (y **Salir** en el Dock) solo cierra la ventana y deja a Cheddar en la barra de menú (por defecto también sale del Dock); la primera vez, un globo bajo el ícono de la barra te lo recuerda. Para salir de verdad, usa **Salir de Cheddar** en el menú de la barra de menú. Cerrar sesión, reiniciar o apagar, y los instaladores, siguen cerrando Cheddar con normalidad. ¿Prefieres el comportamiento clásico? Desactiva **⌘Q mantiene Cheddar en la barra de menú** en *Preferencias → General*.

**Ícono en el Dock** (*Preferencias → General → Dock*):

| Opción | Comportamiento |
|---|---|
| **Solo con la ventana abierta** (predeterminado) | El ícono aparece al abrir la ventana y desaparece al cerrarla (o con ⌘Q); Cheddar sigue funcionando en la barra de menú. |
| **Siempre** | Cheddar sigue en el Dock aunque cierres la ventana. Haz clic en el ícono para abrir la ventana; con clic derecho ves la batería del mouse principal, **Abrir Cheddar** y **Actualizar ahora**. |
| **Nunca** | Solo barra de menú, como Cheddar 1.2. Abre la ventana desde el menú (⌘O). |

Con **Mostrar batería baja en el ícono del Dock** (activado por defecto), el ícono del Dock muestra un globo con el porcentaje del mouse principal cuando está en el umbral de batería baja o por debajo, y no se está cargando.

macOS solo conserva el ícono de una app en el Dock después de salir de ella si la app está fijada. Pulsa **Mantener en el Dock** en *Preferencias → General → Dock* (aparece cuando el ícono en el Dock está en **Siempre**) para fijar Cheddar, o **Quitar del Dock** para soltarlo. El Dock se recarga un segundo; Cheddar nunca cambia el Dock por su cuenta.

Cuando Cheddar arranca al iniciar sesión (o con `--background`) no abre la ventana: aparece en la barra de menú (y en el Dock, si está en **Siempre**). Abrir Cheddar de nuevo desde Finder o Spotlight trae la ventana al frente.

<details><summary>Modo oscuro</summary>

<p align="center"><img src="docs/images/mac-main-dark.png" width="720" alt="Ventana principal de Cheddar en modo oscuro"></p>
</details>

## Animación de inicio

<p align="center"><img src="docs/images/splash.gif" alt="Animación de inicio de Cheddar" width="320"></p>

Al abrir Cheddar (macOS y Windows), el ícono se llena de queso mientras termina la primera lectura de batería (1–2 s). Un clic o <kbd>Esc</kbd> la salta, no aparece cuando Cheddar arranca con el sistema, respeta **Reducir movimiento** y se puede desactivar en **Preferencias → General**.

## Preferencias

| Sección | Opción |
|---|---|
| **Dispositivos** | Lista de mouses detectados (marca, VID:PID, driver, estado), mouse que se muestra en la barra (automático = el de menor batería) y drivers experimentales activados o no |
| **General** | Abrir al iniciar sesión, animación de inicio, intervalo de actualización (30 s, 1, 2 o 5 min) e [idioma](#idiomas) |
| **Dock** | [Ícono en el Dock](#ventana-principal): solo con la ventana abierta (predeterminado), siempre o nunca; y mostrar batería baja en el ícono del Dock |
| **Barra de menú** | Estilo del ícono (mouse con nivel, símbolo del sistema o solo texto) y mostrar u ocultar el porcentaje |
| **Batería baja** | Umbral (5–50 %) y notificación. Se usa rojo por debajo del umbral y naranja por debajo del doble |
| **Actualizaciones** | Buscar actualizaciones automáticamente (activado por defecto), fecha de la última comprobación y botón *Buscar ahora* |

## Idiomas

Cheddar está disponible en **English**, **Español**, **Português (Brasil)** y **简体中文**. Por defecto sigue el idioma del sistema (y usa inglés si no hay traducción). Para elegir otro, ve a **Preferencias → General → Idioma** y pulsa **Reiniciar Cheddar**. La beta de Windows tiene la misma opción en sus Preferencias.

El modo terminal (`--print`, `--list`…) siempre está en inglés, para que la salida que se pega en los issues sea igual para todos. ¿Quieres agregar o mejorar una traducción? Mira [CONTRIBUTING.es.md](CONTRIBUTING.es.md#traducciones).

## Actualizaciones

Cheddar revisa si hay una versión nueva **al abrirse y una vez al día** (también al despertar la Mac, si ya pasaron 24 h). Cuando la hay:

- Aparece **🎉 Actualización disponible: vX.Y.Z** arriba del menú y un puntito en el ícono de la barra.
- Al hacer clic se abre una ventana con las **novedades** del release y los botones **Descargar** (baja el `.dmg`), **Más tarde** y **Omitir esta versión**.
- Si tienes las notificaciones permitidas, recibes **un solo aviso** por versión.

Para instalarla, abre el `.dmg` descargado y arrastra Cheddar a Aplicaciones, reemplazando la versión anterior. También puedes buscar a mano con **Buscar actualizaciones…** en el menú.

> 🔒 **Privacidad:** esta es la única conexión a internet de Cheddar. Solo consulta `https://api.github.com/repos/Wachitugo/cheddar/releases/latest`, sin cookies ni identificadores, y no envía datos tuyos ni de tu mouse. Puedes desactivarla en *Preferencias → Actualizaciones → Buscar actualizaciones automáticamente*.

> 👀 ¿Prefieres enterarte por GitHub? Haz clic en **Watch → Custom → Releases** en el repositorio.

## Medir DPI

¿Tu mouse no tiene software para Mac y no sabes en qué DPI está? Abre **Medir DPI…** desde el menú (⌘D) o desde **Configurar… → Rendimiento**:

1. Elige el mouse (o "Todos los mouses") y la distancia: 5, 10 o 15 cm, o 2, 4 o 6 pulgadas.
2. Pon una regla junto al mouse, pulsa **Empezar** y deslízalo en línea recta esa distancia.
3. Pulsa **Terminar** (o Enter / Espacio). Cheddar muestra el DPI redondeado a pasos de 50 y el valor exacto.

Haz **3 mediciones**: Cheddar muestra el promedio y te avisa si difieren más de un 5 %.

**Cómo funciona.** Cheddar suma las cuentas crudas que envía el sensor (ejes X/Y del report HID) y las divide por las pulgadas recorridas. Estas cuentas no pasan por la aceleración del puntero de macOS, así que el resultado es el DPI real del mouse. La herramienta **solo mide: no cambia el DPI**. Los mouses con *angle snapping* o *motion sync* pueden variar ±3 %.

**Permiso.** Para leer ese movimiento crudo, macOS pide el permiso **Monitoreo de entrada** (*Ajustes del Sistema → Privacidad y seguridad → Monitoreo de entrada*). Cheddar lo pide solo al usar la herramienta, abre el mouse únicamente mientras mides, no lo "captura" (el puntero se sigue moviendo con normalidad) y no lee el teclado ni guarda nada, salvo el último DPI medido de cada mouse.

## Uso por terminal

```sh
APP=/Applications/Cheddar.app/Contents/MacOS/Cheddar

$APP --print   # lee la batería de todos los mouses compatibles
# [Verified] AJAZZ AJ159 Pro (AJAZZ / Attack Shark, 3151:402D): 100%

$APP --list    # lista todas las colecciones HID (para reportar mouses nuevos)
# VID:PID    Page:Usage  Transport   Driver                 Product · Interface collections
# 3151:402D  FFFF:0002   USB         ajazz-sonix-8k         AJAZZ 2.4G 8K · Collections: FFFF:0002, …

$APP --list --verbose   # además imprime el report descriptor de cada interfaz en hexadecimal

$APP --measure-dpi 10   # mide el DPI moviendo el mouse 10 cm (Enter para empezar y terminar)
# DPI ≈ 800 (exact: 803)

$APP --check-updates   # muestra la versión local, la última publicada y si hay actualización
```

La salida del modo terminal siempre está en inglés (ver [Idiomas](#idiomas)).

> [!NOTE]
> `--measure-dpi` necesita que tu app de terminal (Terminal, iTerm…) tenga el permiso *Monitoreo de entrada*.

## Ajustes por software

Como la mayoría de los fabricantes no tiene software para Mac, Cheddar incluye **ajustes que funcionan con cualquier mouse** porque se aplican en macOS, sin el protocolo del fabricante. Están en **Preferencias → Mouse** y en la pestaña **Ajustes de Cheddar** de **Configurar…**. Se aplican mientras Cheddar está abierto, y **Restablecer valores del sistema** lo deja todo como estaba.

| Ajuste | Qué hace | Permiso |
|---|---|---|
| 📏 **Medir DPI** | DPI real del sensor con una regla ([detalles](#medir-dpi)) | Monitoreo de entrada |
| 📈 **Medir polling rate** | Reports por segundo mientras mueves el mouse en círculos durante 3 s (promedio, máximo y frecuencia estándar más cercana) | Monitoreo de entrada |
| 🎯 **Desactivar aceleración** | Movimiento 1:1, ideal para juegos | — |
| 🎚️ **Aceleración y sensibilidad** | Curva de aceleración de macOS (0–3) y multiplicador de sensibilidad (×0,25 – ×4) | — |
| 🖱️ **Botones** | Botón 3 (rueda), 4 y 5 (laterales) → Atrás, Adelante, Mission Control, Mostrar escritorio, Launchpad, Cambiar de app, atajo de teclado personalizado o Desactivar. Por defecto, 4 = Atrás y 5 = Adelante | Accesibilidad |
| 🔃 **Scroll** | Invertir la dirección **solo en el mouse** (el trackpad no cambia), velocidad (×0,5 – ×5) y scroll lineal de N líneas sin suavizado ni aceleración | Accesibilidad |

**Por qué cada permiso:**

- **Monitoreo de entrada:** lo usan las mediciones para leer las cuentas crudas del sensor. Solo se pide al medir y el mouse solo se abre durante la medición.
- **Accesibilidad:** macOS lo exige para modificar clics y scroll (un `CGEventTap`). Cheddar solo intercepta los botones extra y la rueda, nunca el teclado. Si quitas el permiso, el tap se apaga solo y el mouse vuelve a su comportamiento normal.
- La aceleración y la sensibilidad no piden permisos: usan `IOHIDServiceClientSetProperty`, la API pública de IOKit con la que macOS aplica su propia preferencia de velocidad del mouse.

> [!NOTE]
> Los botones y el scroll se aplican a **todos los mouses**: macOS no indica de forma fiable qué mouse envió cada clic. El scroll distingue la rueda (eventos discretos) del trackpad y el Magic Mouse (eventos continuos). La sensibilidad cambia la resolución que macOS asume para el mouse; si en tu modelo no tiene efecto, cambia el DPI del mouse.

## Configuración del mouse por hardware (en desarrollo)

Los ajustes que se guardan **en la memoria del mouse** necesitan el protocolo del fabricante:

| | Por software (cualquier mouse) | Por hardware (según el modelo) |
|---|:--:|:--:|
| Aceleración y sensibilidad del puntero | ✅ | — |
| Botones extra y atajos | ✅ (mientras Cheddar está abierto) | 🔜 en la memoria del mouse |
| Scroll (invertir, velocidad, lineal) | ✅ | — |
| Medir DPI y polling rate | ✅ | — |
| DPI por etapas, polling rate | — | 🔜 |
| LOD, debounce, angle snapping, ripple, motion sync | — | 🔜 |
| Tiempo de reposo, RGB, perfiles | — | 🔜 |

> [!WARNING]
> **Todavía no hay ningún modelo con configuración de hardware habilitada.** En **Configurar…**, cada ajuste indica *"Requiere el protocolo del fabricante"* y si para ese modelo hay un *protocolo documentado, sin verificar* o ninguno. Al lado de DPI y polling rate se ve el valor medido y un botón **Medir**.

¿Por qué? El **AJ159 Pro con receptor `3151:402D` no responde al protocolo de configuración documentado** para otros modelos AJAZZ (solo responde a la consulta de batería). Enviar comandos sin verificar puede dejar el mouse desconfigurado. Para habilitarlo se necesita una **captura del software oficial** haciendo cada cambio. Mira cómo en [Capturar protocolo](CONTRIBUTING.es.md#capturar-protocolo).

## Cómo funciona

1. Un `IOHIDManager` enumera los dispositivos HID **sin abrirlos**, por eso no hace falta el permiso de *Monitoreo de entrada*, y avisa cuando se conectan o desconectan.
2. Cada colección se compara con los drivers registrados (`DriverRegistry`), revisando todos los usage pairs de la interfaz y no solo el primario. El primero que la reconoce se encarga de ella, y las colecciones del mismo receptor se agrupan para no duplicar el mouse.
3. El driver abre **solo** la colección que necesita (normalmente una interfaz *vendor*) y hace una **consulta de estado**: un feature report, un output report con respuesta o la escucha pasiva de los reports que el receptor ya envía.
4. Las lecturas se hacen en una cola en segundo plano con timeouts cortos, así que un mouse dormido nunca bloquea la app.

En [docs/PROTOCOL.md](docs/PROTOCOL.md) está el protocolo de cada familia de receptores, con ejemplos de frames reales.

## Solución de problemas

<details>
<summary><b>La barra muestra <code>--</code></b></summary>

- Comprueba que el receptor esté conectado y el mouse encendido. Mueve el mouse para despertarlo y pulsa **Actualizar ahora**.
- Ejecuta `--list`. Si tu receptor aparece pero sin driver (`-`), tu mouse todavía no es compatible: [repórtalo](https://github.com/Wachitugo/cheddar/issues/new?template=new_device.yml).
- Si es un driver 🧪, revisa que **Usar drivers experimentales** esté activado.
</details>

<details>
<summary><b>El número se ve atenuado</b></summary>

El mouse está en reposo o apagado y la app muestra la última lectura que conoce. Vuelve a la normalidad apenas el mouse responda.
</details>

<details>
<summary><b>macOS dice que la app "no se puede abrir" o "está dañada"</b></summary>

Es Gatekeeper, porque la app no está notarizada por Apple. Ejecuta `xattr -dr com.apple.quarantine /Applications/Cheddar.app` o ábrela con clic derecho → **Abrir**.
</details>

<details>
<summary><b>El botón «Permitir» no hace nada / perdí los permisos tras actualizar</b></summary>

macOS muestra el aviso de un permiso **una sola vez**. Si ya respondiste antes, o si la app cambió de firma (pasa al actualizar una versión con firma *ad-hoc*), el botón no muestra nada. Cheddar abre entonces **Ajustes del Sistema** y te muestra los pasos:

1. Ve a **Ajustes del Sistema → Privacidad y seguridad → Monitoreo de entrada** (para Medir DPI/polling) o **Accesibilidad** (para botones y scroll).
2. Activa **Cheddar** en la lista. Si no aparece, pulsa **+** y elige `Cheddar.app` en Aplicaciones (el botón **Mostrar Cheddar en el Finder** del aviso te la deja a mano para arrastrarla).
3. Si ya estaba activado, **quítalo con −** y vuelve a añadirlo: la entrada vieja pertenece a la versión anterior.
4. Si macOS lo pide, pulsa **Reiniciar Cheddar**.

Si apagarlo y prenderlo no funciona (pasa a menudo al actualizar desde la 1.0 o la 1.1), reinicia el permiso desde la **Terminal** y vuelve a intentarlo:

```sh
tccutil reset ListenEvent io.github.wachitugo.cheddar     # Monitoreo de entrada
tccutil reset Accessibility io.github.wachitugo.cheddar   # Accesibilidad
```

Después vuelve a abrir Cheddar y pulsa **Permitir**: el aviso de macOS aparece otra vez.

El aviso se actualiza solo al volver a la app. Las versiones publicadas con firma estable conservan los permisos al actualizar (ver [CONTRIBUTING](CONTRIBUTING.es.md#firma-estable-y-permisos)).
</details>

<details>
<summary><b>"Abrir al iniciar sesión" no funciona</b></summary>

Mueve la app a `/Applications` antes de activarlo. Si la mueves después, desactívalo y vuelve a activarlo. También puedes revisarlo en **Ajustes del Sistema → General → Ítems de inicio**.
</details>

<details>
<summary><b>El porcentaje no coincide con el del software oficial</b></summary>

Algunos receptores informan la carga en pasos (de 10 % o 25 %) o la congelan mientras el mouse está cargando. Si la diferencia es grande, abre un [bug](https://github.com/Wachitugo/cheddar/issues/new?template=bug_report.yml) con la salida de `--print`.
</details>

## Estructura del proyecto

```
cheddar/
├── Sources/Cheddar/
│   ├── App.swift                  # punto de entrada y modo terminal (--print, --list)
│   ├── AppDelegate.swift          # ítem de la barra, menú, timer y ventanas
│   ├── Core/
│   │   ├── DeviceManager.swift    # detección en caliente y lecturas en segundo plano
│   │   ├── Localization.swift     # helper L() y selección de idioma
│   │   ├── Models.swift           # HIDDeviceInfo, DetectedMouse, BatteryReading…
│   │   ├── Settings.swift         # preferencias (UserDefaults)
│   │   └── Notifier.swift         # avisos de batería baja
│   ├── Drivers/
│   │   ├── BatteryDriver.swift    # protocolo + registro de drivers
│   │   ├── ConfigurableDriver.swift # arquitectura para configurar mouses (DPI, polling…)
│   │   ├── HIDChannel.swift       # E/S HID síncrona con timeouts
│   │   ├── RongyuanDriver.swift   AjazzCompxDriver.swift  AjazzXctechDriver.swift
│   │   ├── AttackSharkDriver.swift   LogitechHIDPPDriver.swift  RazerDriver.swift
│   │   └── GenericHIDBatteryDriver.swift
│   └── UI/                        # ícono de la barra, tarjetas, preferencias y configuración
├── Tests/                         # pruebas de parsers, timeouts y descriptores HID (make test)
├── Resources/                     # Info.plist, AppIcon.icns y traducciones <idioma>.lproj
├── scripts/                       # build, firma, pruebas, verificación de traducciones y enlaces, íconos, previews y notas de release
├── windows/                       # beta de Windows (.NET 8): Core, app de bandeja, CLI, tests y traducciones .resx
└── docs/                          # PROTOCOL.md, ADDING_A_DRIVER, WINDOWS-BETA-TESTING, notas de release e imágenes
```

## Roadmap

- [x] Lectura de batería multimarca con detección en caliente
- [x] Aviso de batería baja, preferencias e inicio de sesión
- [x] Arquitectura de configuración (`ConfigurableDriver`, ventana por dispositivo)
- [x] Aviso de actualizaciones
- [x] Versión para Windows (beta): bandeja del sistema, mismos drivers, Medir DPI/polling
- [x] App y documentación en English, Español, Português y 简体中文
- [ ] Verificar en hardware los drivers 🧪 (Attack Shark, Logitech, Razer y otras variantes de AJAZZ)
- [ ] Estado de carga en el receptor AJAZZ 2.4G 8K (el byte candidato está identificado, pero falta confirmarlo)
- [ ] Más marcas: Corsair, MCHOSE, Rapoo, G-Wolves (protocolo antiguo)… ([busca contribuciones](CONTRIBUTING.es.md))
- [ ] Verificar la beta de Windows en hardware real ([guía para testers](docs/WINDOWS-BETA-TESTING.es.md))
- [ ] Historial y gráfico de descarga
- [ ] Firma y notarización con Apple Developer ID
- [ ] **Configuración de dispositivos** (DPI, polling rate, botones, RGB, LOD…). Está **deshabilitada a propósito**: escribir comandos sin verificar puede dejar el mouse desconfigurado. Cada capacidad se habilitará por modelo solo cuando su protocolo esté capturado del driver oficial y probado en hardware real.

## Contribuir

¡Las contribuciones son bienvenidas, sobre todo los **drivers nuevos**, las **verificaciones** de los experimentales y las **traducciones**!

- Lee la [guía de contribución](CONTRIBUTING.es.md) y el [Código de conducta](CODE_OF_CONDUCT.es.md).
- Para agregar una marca, sigue [docs/ADDING_A_DRIVER.es.md](docs/ADDING_A_DRIVER.es.md).
- Para reportar un problema de seguridad, consulta [SECURITY.md](SECURITY.md) (tiene una nota en español).

## Testers de la comunidad

Gracias a quienes probaron Cheddar en su propio hardware y convirtieron un driver 🧪 en ✅:

| Tester | Dispositivo | Plataforma | Reporte |
|---|---|---|---|
| [@FCollante](https://github.com/FCollante) | Attack Shark X8 Plus (receptor Xenta `1D57:FA60`) | macOS | [#1](https://github.com/Wachitugo/cheddar/issues/1) |

¿Tienes un mouse 🧪? [Ayuda a verificarlo](#ayuda-a-verificar-tu-mouse) y tu nombre aparecerá aquí.

## Créditos

Cheddar **reimplementa** protocolos que otros proyectos documentaron públicamente. **No se copió código** de ninguno de ellos, solo se usaron sus descripciones de los formatos de mensajes:

| Proyecto | Licencia | Aporte |
|---|---|---|
| [Aiacos/ajazz-control-center](https://github.com/Aiacos/ajazz-control-center) | GPL-3.0 | Consulta `0xF7` de los receptores AJAZZ "2.4G 8K" |
| [Rafael-Ibarra-Beltran/aj159-battery-plasmoid](https://github.com/Rafael-Ibarra-Beltran/aj159-battery-plasmoid) | MIT | Feature report `0x0C` de los receptores AJAZZ Compx |
| [Khabarovsk6000/Ajazz-AJ159P-Linux](https://github.com/Khabarovsk6000/Ajazz-AJ159P-Linux) | MIT | Query `0x10` y frames `C0` del receptor XCTECH |
| [Attack-Shark-Battery-KDE](https://gitlab.com/kxinha/Attack-Shark-Battery-KDE) y [daeoxide/attackshark-battery-windows](https://github.com/daeoxide/attackshark-battery-windows) | MIT | Frames pasivos `03 MM 40 ST NN` de Attack Shark |
| [Solaar](https://github.com/pwr-Solaar/Solaar) | GPL-2.0 | Referencia (solo hechos) de las features de batería HID++ 2.0, los registros HID++ 1.0, los PIDs de receptores de Logitech y los flags de `0x1F20` ADC Measurement de los audífonos Logitech G |
| [openrazer](https://github.com/openrazer/openrazer) | GPL-2.0 (driver) | Formato (solo hechos) de los reports de 90 bytes de Razer, PIDs y transaction IDs |
| [qu1ncky/BatteryTray](https://github.com/qu1ncky/BatteryTray) | MIT | Lista de receptores Rongyuan y significado de los bytes de la consulta `0xF7` |
| [krisgfx9/Wireless-Device-Battery-Monitor](https://github.com/krisgfx9/Wireless-Device-Battery-Monitor) | GPL-3.0 (solo hechos) | Consulta de ID de modelo de los receptores Rongyuan (AJ159 / AJ179) |
| [vamyane/MousePower](https://github.com/vamyane/MousePower) | MIT | Variante DAREU (feature `0x08` → input `0x09`) |
| [qu1ncky/BatteryTray](https://github.com/qu1ncky/BatteryTray) | MIT | Tabla de modelos Xenta (X8 SE `02`, X8 Plus `06`, X8 Pro `08`…), PIDs por cable y la colección `FF00:0001` del receptor `FA65` |
| [MoFeng2223/BrimDeck](https://github.com/MoFeng2223/BrimDeck) | Apache-2.0 | Receptor `1D57:FA62` y tabla de modelos Attack Shark |
| [LaRataRene/rescue-whale](https://github.com/LaRataRene/rescue-whale) | MIT | Protocolo Compx del Attack Shark X8 Ultra (`3554:FB43`/`FB44`) |
| [ferloom](https://github.com/ferloom/Wireless-Device-Battery-Monitor) y [krisgfx9](https://github.com/krisgfx9/Wireless-Device-Battery-Monitor) Wireless-Device-Battery-Monitor | GPL-3.0 (solo hechos) | Frames reales del X8 Pro y X8 SE usados en los tests |
| [flozz/rivalcfg](https://github.com/flozz/rivalcfg) | WTFPL | Comandos de batería `0x92`/`0xD2` y `AA 01` de SteelSeries y sus PIDs |
| [3F3Feng/trafficmonitor-mousemonitor](https://github.com/3F3Feng/trafficmonitor-mousemonitor) | MIT | Colección `0xFFC0` y decodificación del nivel en SteelSeries |
| [okms/haste-control](https://github.com/okms/haste-control) | MIT | Protocolo del HyperX Pulsefire Haste Wireless (heartbeat `0x51`), verificado en macOS |
| [werquess/ajazz-aj139-macos](https://github.com/werquess/ajazz-aj139-macos) | MIT | Protocolo del AJAZZ AJ139 V2 MC (`PROTOCOL.md`, comando `0x30`) |
| [OpenMouse-Project/mouse-protocol](https://github.com/OpenMouse-Project/mouse-protocol) | AGPL-3.0 (solo hechos) | Lectura `0B 13` de los receptores AJAZZ AJ200 / AJ200P |
| [ferloom/Wireless-Device-Battery-Monitor](https://github.com/ferloom/Wireless-Device-Battery-Monitor) | GPL-3.0 (solo hechos) | PIDs y nombres de receptores Compx (VGN, ATK, HATOR, Scyrox…), Darmoshark M3 PRO, Ninjutso Ten / Sora V2, AJ179 V2 MAX (checksum y enlace), Hitscan, HyperX |
| [mohammed-just/attack-shark-r6-cli](https://github.com/mohammed-just/attack-shark-r6-cli) | GPL-2.0 (solo hechos) | Consulta Sinowealth de los Attack Shark R6 / R8 / R5 / M5 Ultra |
| [santeri3700/hyperx_pulsefire_dart_reverse_engineering](https://github.com/santeri3700/hyperx_pulsefire_dart_reverse_engineering) | CC0-1.0 | Consulta de batería del HyperX Pulsefire Dart |
| [seerge/g-helper](https://github.com/seerge/g-helper) | GPL-3.0 (solo hechos) | Comando `12 07` de los mouses ASUS ROG / TUF |
| [HeyOkay/HaloBattery](https://github.com/HeyOkay/HaloBattery) | MIT | Notas de protocolo y confirmaciones en hardware: HyperX Haste 2, Glorious, LAMZU, Pulsar/VXE/ATK/VGN/Zaopin/Teevolution, Ninjutso Sora V3, Darmoshark, SteelSeries, WLmouse, G-Wolves, Endgame Gear, DAREU, Fantech, VAXEE, ZOWIE, Finalmouse, Keychron, receptores Logitech, tabla de modelos Pulsar (customer id 87), Pulsar X2 V3, Attack Shark R5/R6/R8/M5 Ultra, ASUS, Cooler Master, CHERRY, Machenike y MSI (cada proveedor cita su fuente original) |
| [sizzlins/vxe-mouse-battery](https://github.com/sizzlins/vxe-mouse-battery) | MIT | Paquete Compx de 16 bytes (report `0x08`) y su checksum, verificado en VXE R1 PRO |
| [Ryu-CZ/hid-glorious-battery](https://github.com/Ryu-CZ/hid-glorious-battery) y [korkje/mxw](https://github.com/korkje/mxw) | GPL-2.0 / — | Consulta `00 00 02 02 00 83` de Glorious (Sinowealth) |
| [ayasaki-exs/darmoshark-battery](https://github.com/ayasaki-exs/darmoshark-battery) | GPL-2.0 | Consulta de energía y formatos de respuesta de Darmoshark (Nordic) |
| [LennardKittner/HyperHeadset](https://github.com/LennardKittner/HyperHeadset) | MIT | Consultas de batería y de carga de los audífonos HyperX Cloud Flight, Cloud II, Cloud Alpha y Cloud III S Wireless, y la tabla de voltajes del Cloud Flight |
| [kondinskis/hyperx-cloud-flight](https://github.com/kondinskis/hyperx-cloud-flight) y [srn/hyperx-cloud-flight-wireless](https://github.com/srn/hyperx-cloud-flight-wireless) | MIT | Report de batería de los HyperX Cloud Flight Wireless (`21 FF 05`, milivoltios) |
| [Sapd/HeadsetControl](https://github.com/Sapd/HeadsetControl) | GPL-3.0 (solo hechos) | Contraste de los protocolos de los audífonos HyperX; PIDs y curvas de voltaje de los audífonos Logitech G |

> [!IMPORTANT]
> Este proyecto **no está afiliado ni respaldado** por AJAZZ, Attack Shark, Logitech, Razer, SteelSeries, HyperX, Glorious, Pulsar, LAMZU, VXE, ATK, VGN, Zaopin, Teevolution, Ninjutso, Darmoshark, WLmouse, G-Wolves, Endgame Gear, DAREU, Fantech, Redragon, VAXEE, BenQ ZOWIE, Finalmouse, Keychron, Corsair, MCHOSE, Rapoo ni Apple. Las marcas mencionadas pertenecen a sus respectivos dueños.

## 💖 Apoya el proyecto

Cheddar es **gratis y open source**, y lo seguirá siendo. Nació porque quería ver la batería de mi mouse en la Mac y no existía nada parecido. Si a ti también te sirve, estas son formas de apoyar (casi todas sin dinero):

- ⭐ **Dale una estrella al repo**: ayuda a que otras personas con Mac lo encuentren.
- 🖱️ **Reporta tu mouse** con `--list` aunque todavía no sea compatible. Cada reporte acerca un driver nuevo.
- 🧪 **Prueba un driver experimental** y cuéntanos si la lectura coincide con la oficial.
- 🌍 **Mejora una traducción** o agrega un idioma nuevo.
- 🛠️ **Contribuye un driver** o una mejora ([cómo empezar](CONTRIBUTING.es.md)).
- 📣 **Compártelo** en tu comunidad de mouses o de Mac.

Y si quieres apoyarlo con un café, ¡muchas gracias! Ayuda a comprar mouses de otras marcas para probarlos y agregar soporte:

<p align="center">
  <a href="https://ko-fi.com/wachitugo"><img src="https://ko-fi.com/img/githubbutton_sm.svg" alt="Invítame un café en Ko-fi"></a>
</p>

## Licencia

[MIT](LICENSE) © 2026 Wachitugo
