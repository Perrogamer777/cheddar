<div align="center">

[English](README.md) | [Español](README.es.md) | **Português** | [简体中文](README.zh-CN.md)

<img src="docs/images/app-icon.png" width="128" alt="Ícone do Cheddar">

# Cheddar

**A bateria e as configurações do seu mouse gamer, na barra de menus do macOS.**

Multimarca, nativo e sem drivers do fabricante.

[![macOS 13+](https://img.shields.io/badge/macOS-13%2B-000000?logo=apple&logoColor=white)](#requisitos)
[![Swift](https://img.shields.io/badge/Swift-5.9%2B-F05138?logo=swift&logoColor=white)](https://swift.org)
[![Licença: MIT](https://img.shields.io/badge/licença-MIT-blue)](LICENSE)
[![Sem dependências](https://img.shields.io/badge/dependências-0-brightgreen)](#como-funciona)
[![Build](https://github.com/Wachitugo/cheddar/actions/workflows/build.yml/badge.svg)](https://github.com/Wachitugo/cheddar/actions/workflows/build.yml)
[![Windows beta](https://github.com/Wachitugo/cheddar/actions/workflows/windows.yml/badge.svg)](https://github.com/Wachitugo/cheddar/actions/workflows/windows.yml)

### Baixar

<a href="https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar.dmg"><img src="https://img.shields.io/badge/Baixar_para_macOS-.dmg-FFB020?style=for-the-badge&logo=apple&logoColor=white" alt="Baixar para macOS (.dmg)"></a>
<a href="https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-Setup.exe"><img src="https://img.shields.io/badge/Baixar_para_Windows_(beta)-instalador_.exe-0078D4?style=for-the-badge&logo=windows&logoColor=white" alt="Baixar para Windows (beta) — instalador"></a>

<sub>macOS 13 ou posterior (Apple Silicon e Intel) · Windows 10/11 <b>beta</b> (instalador x64 · <a href="https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-Setup-arm64.exe">instalador ARM64</a> · <a href="https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-Windows.zip">.zip portátil</a>) · <a href="#instalação">Como instalar</a> · <a href="https://github.com/Wachitugo/cheddar/releases">Todas as versões</a></sub>

<img src="docs/images/menu-preview.png" width="420" alt="Menu do Cheddar com vários mouses">

<sub>Prévia gerada com <code>make previews</code> usando dados de exemplo.</sub>

</div>

---

Os fabricantes de mouses gamer (AJAZZ, Attack Shark, Razer…) quase nunca lançam seus programas para Mac, e o macOS não mostra a bateria de mouses com receptor 2.4 GHz. O **Cheddar** 🧀 conversa diretamente com o receptor via HID e mostra a porcentagem na barra de menus, sem instalar drivers nem processos em segundo plano do fabricante.

## Sumário

- [Recursos](#recursos)
- [Compatibilidade](#compatibilidade)
- [Plataformas](#plataformas)
- [Windows (beta)](#windows-beta)
- [Instalação](#instalação)
- [Uso](#uso)
- [Janela principal](#janela-principal)
- [Animação de abertura](#animação-de-abertura)
- [Preferências](#preferências)
- [Idiomas](#idiomas)
- [Atualizações](#atualizações)
- [Medir DPI](#medir-dpi)
- [Linha de comando](#linha-de-comando)
- [Ajustes por software](#ajustes-por-software)
- [Configuração do mouse por hardware (em desenvolvimento)](#configuração-do-mouse-por-hardware-em-desenvolvimento)
- [Como funciona](#como-funciona)
- [Solução de problemas](#solução-de-problemas)
- [Roadmap](#roadmap)
- [Contribuir](#contribuir)
- [Testadores da comunidade](#testadores-da-comunidade)
- [Créditos](#créditos)
- [💖 Apoie o projeto](#-apoie-o-projeto)
- [Licença](#licença)

## Recursos

- 🖱️ **Multimarca**: um driver por família de receptor (AJAZZ, SteelSeries, HyperX, Glorious, Pulsar, VXE/ATK, LAMZU, Attack Shark, Logitech, Razer, Ninjutso, Darmoshark e mouses Bluetooth).
- ⌨️ **Teclados também**: teclados Bluetooth (Keychron, MX Keys, Magic Keyboard, NuPhy, Lofree…) e teclados que informam a bateria com os usos padrão de HID, agrupados separados dos mouses e com limite próprio de bateria baixa se quiser. Somente leitura, como todo o resto ([detalhes](#teclados)).
- 🎧 **Headsets também** (macOS): headsets sem fio HyperX (Cloud Flight, Cloud II, Cloud Alpha e Cloud III S Wireless) e Logitech G (G733, G933, G935, G533, PRO, PRO X e PRO X 2), com ícone de headset e grupo próprio. Somente leitura, como todo o resto ([detalhes](#headsets)).
- 📊 **Vários mouses ao mesmo tempo**: um cartão por dispositivo com nível, estado de carga e horário da última leitura.
- 🎯 **Ícone próprio na barra**: um mouse que se enche conforme a carga, para não ser confundido com a bateria do seu Mac. Fica vermelho quando a bateria está baixa.
- 🔔 **Aviso de bateria baixa** com limite configurável (uma notificação por mouse, sem spam).
- 🎉 **Aviso de atualizações**: o menu avisa quando sai uma versão nova, com as novidades e um botão para baixá-la.
- 🔌 **Conexão a quente**: detecta na hora quando você conecta ou desconecta um receptor.
- 😴 **Mouse em repouso**: mantém a última leitura e a mostra esmaecida.
- 📏 **Medir DPI**: calcula o DPI real do seu sensor com uma régua, sem drivers do fabricante ([como funciona](#medir-dpi)).
- 🔒 **Somente leitura e sem permissões especiais**: ler a bateria não pede *Monitoramento de Entrada* nem senha de administrador, e o app só se conecta a `api.github.com` para verificar atualizações (dá para desativar). Nunca envia dados sobre você ou seu mouse. As medições e os ajustes de botões e rolagem só pedem permissão quando você os usa.
- 🌍 **No seu idioma**: English, Español, Português (Brasil) e 简体中文, conforme o sistema ou escolhido nas Preferências ([detalhes](#idiomas)).
- 🪶 **Leve**: Swift nativo (AppKit + SwiftUI), binário universal (Apple Silicon + Intel) e zero dependências.
- ⌨️ **Modo linha de comando** (`--print`, `--list`) para diagnosticar e informar mouses novos.
- 🎛️ **Ajustes por software para qualquer mouse**: desativar a aceleração, sensibilidade, botões laterais (Voltar/Avançar, Mission Control, atalhos…), inverter a rolagem só no mouse e rolagem linear ([detalhes](#ajustes-por-software)).
- 📈 **Medir polling rate**: os reports por segundo reais do seu mouse.
- ⚙️ **Pronto para configurar o hardware**: a arquitetura para estágios de DPI, polling rate e botões na memória do mouse já existe e será habilitada por modelo à medida que os protocolos forem verificados.

<p align="center"><img src="docs/images/statusbar-preview.png" width="420" alt="Estilos do ícone na barra de menus"></p>

## Compatibilidade

| Status | Significado |
|:--:|---|
| ✅ | **Verificado**: testado em hardware real |
| 🧪 | **Experimental**: implementado a partir da documentação de outros projetos, sem teste em hardware. [Ajude a verificar!](#ajude-a-verificar-seu-mouse) |
| 🔜 | **Planejado**: contribuições são bem-vindas |

| Marca | Modelos / receptor | VID:PID | Status | Fonte |
|---|---|---|:--:|---|
| **AJAZZ** | AJ159 Pro com o receptor "AJAZZ 2.4G 8K" ¹ | `3151:402D` | ✅ | ajazz-control-center, BatteryTray |
| AJAZZ | AJ159 APEX (base 8K) e outros receptores SONiX "8K" | `3151:5007`, `3151:*` com "8K" | 🧪 | BatteryTray (receptores Rongyuan) |
| AJAZZ | AJ159 com receptor Compx (sem fio / cabo) | `248A:5B2F`, `248A:5B2E` | 🧪 | aj159-battery-plasmoid |
| AJAZZ | AJ159P / AJ159 Pro e AJ179 V2 MAX com chip XCTECH (receptor e cabo) | `249A:5C2F`; cabo `248A:5C2E`, `248A:5D2E` | 🧪 | Ajazz-AJ159P-Linux, HaloBattery, Wireless-Device-Battery-Monitor (apenas fatos) |
| AJAZZ | AJ139 V2 MC (receptor / cabo) | `A8A5:2255`, `A8A4:2255` | 🧪 | ajazz-aj139-macos |
| AJAZZ | AJ200 / AJ200P "NL AI" (receptores) | `363C:ED00`, `ED05`, `ED08`, `ED0A`, `ED0C`, `ED1C`, `ED1E`, `ED26`, `FC08`, `FC0A`, `FC0C`, `FC1C`, `FC1E`, `FC26` | 🧪 | OpenMouse mouse-protocol (apenas fatos) |
| AJAZZ | AJ199 4K, AJ179 V2 (receptor Compx) | `3554:F567`, `F514` | 🧪 | Wireless-Device-Battery-Monitor (apenas fatos) |
| Rongyuan / ROYUAN | Receptores 2.4G da família Rongyuan (Akko, MonsGeek, Epomaker, Dareu, Attack Shark R3…) ² | 88 PIDs de `3151`, `0C45`, `05AC`… | 🧪 | BatteryTray |
| **Attack Shark** | X11, X3, X6, R1, V3 Pro, V6, G3 (receptor Xenta; também com cabo) | `1D57:FA60`, `FA62`, `FA65`; cabo `FA55`, `2155` | 🧪 | Attack-Shark-Battery-KDE, attackshark-battery-windows, BatteryTray |
| Attack Shark | **Série X8**: X8 SE, X8 Pro (receptor Xenta / 8K; X8 Pro com cabo) | `1D57:FA60`, `FA62`, `FA65`; cabo `1D57:2126` | 🧪 | BatteryTray, BrimDeck, Wireless-Device-Battery-Monitor (frames) |
| Attack Shark | **X8 Plus** (receptor Xenta, código de modelo `06`) | `1D57:FA60` | ✅ | verificado por [@FCollante](https://github.com/FCollante) ([#1](https://github.com/Wachitugo/cheddar/issues/1)) |
| Attack Shark | **X8 Ultra / R11 Ultra** (receptor Compx 8K compartilhado / cabo) | `3554:FB44`, `3554:FB43` | 🧪 | rescue-whale, HaloBattery |
| Attack Shark | R5 Ultra, R6, R8, M5 Ultra (Sinowealth) | `373E:0046`, `0047`, `0021`, `0022`, `003A`, `003B`, `0050`, `0051` | 🧪 | HaloBattery, attack-shark-r6-cli (apenas fatos) |
| **Logitech** | Receptores Lightspeed (`C539`, `C53A`, `C53D`, `C53F`, `C541`, `C545`, `C547`, `C54D`), Unifying (`C52B`, `C532`), Nano (`C52F`, `C534`, `C531`…), Bolt (`C548`) e PRO X3 (`C54F`, `C0A9`): G Pro X Superlight 1/2, G502 X, G305, G703/G903, MX Master 3/3S, MX Anywhere… | `046D:*` | 🧪 | Solaar (apenas fatos), HaloBattery |
| Logitech | **Headsets G** (dongle USB, HID++): G733 (`0AB5`, `0AFE`, `0B1F`), G933 (`0A5B`), G935 (`0A87`), G533 (`0A66`), G PRO (`0AA7`), G PRO X (`0AAA`, `0ABA`), G PRO X 2 (`0AFB`, `0AFC`) | `046D:*` (coleção `FF43:0202`) | 🧪 | HeadsetControl (apenas fatos), Solaar (apenas fatos) |
| **Razer** | Viper V2/V3 Pro, DeathAdder V3 Pro/HyperSpeed, Basilisk V3 Pro/X HyperSpeed, Orochi V2, Naga V2 Pro, Cobra Pro, dongles HyperSpeed… (report de 90 bytes) | `1532:*` | 🧪 | openrazer (apenas fatos) |
| **SteelSeries** | Aerox 3 / 5 / 9 Wireless, Prime (Mini) Wireless | `1038:1838`, `183A`, `1878`, `187A`, `1852`, `1854`, `185C`, `185E`, `1860`, `1862`, `1858`, `185A`, `1874`, `1876`, `1840`, `1842`, `1848`, `184A` | 🧪 | rivalcfg, HaloBattery |
| SteelSeries | Rival 3 Wireless (Gen 1 e 2), Rival 650 Wireless | `1038:1830`, `1872`, `1726`, `172B` | 🧪 | rivalcfg |
| **HyperX** | Pulsefire Haste Wireless (receptor / cabo) | `03F0:028E`, `03F0:048E` | 🧪 | haste-control |
| HyperX | Pulsefire Haste 2 Wireless, Haste 2 Mini, Haste 2 Core Wireless, Pulsefire Saga Pro | `03F0:0D97`, `0F98`, `0DA0`, `0AB5`, `06BF` | 🧪 | HaloBattery, ngenuity-linux-cli |
| HyperX | Pulsefire Dart (receptor) | `0951:16E1` | 🧪 | hyperx_pulsefire_dart_reverse_engineering |
| HyperX | Headset **Cloud Flight Wireless** | `0951:1723` | ✅ | verificado por [@Perrogamer777](https://github.com/Perrogamer777) |
| HyperX | Headset Cloud Flight Wireless (outro PID) | `0951:16C4` | 🧪 | HyperHeadset, hyperx-cloud-flight, hyperx-cloud-flight-wireless, HeadsetControl (apenas fatos) |
| HyperX | Headset Cloud II Wireless (versão HP) | `03F0:0696`, `03F0:018B` | 🧪 | HyperHeadset, HeadsetControl (apenas fatos) |
| HyperX | Headset Cloud Alpha Wireless | `03F0:098D` | 🧪 | HyperHeadset, HeadsetControl (apenas fatos) |
| HyperX | Headset Cloud III S Wireless | `03F0:02CC` | 🧪 | HyperHeadset, HeadsetControl (apenas fatos) |
| **Glorious** | Model O, O-, D e D- Wireless (receptor e cabo) | `258A:2022`, `2024`, `2023`, `2025`, `2011`, `2013`, `2012`, `2014` | 🧪 | HaloBattery, mxw |
| Glorious | Série 2: Model O 2 Wireless, Model O PRO Wireless, Model D 2 PRO | `258A:2033`, `2027`, `2034`, `2036`, `201A` | 🧪 | GloriousBatteryMonitor-Go, Wireless-Device-Battery-Monitor (apenas fatos) |
| **WLmouse** | Beast X, Beast X Max, Beast X Mini Pro | `36A7:A887`, `A880`, `A881`, `A868` | 🧪 | mouse-battery-tray via HaloBattery |
| **G-Wolves** | Receptor 8K compartilhado; HTS Plus, Lycan, HTXU, Fenrir Pro/Asym, HTX Mini, WARG, HTM Plus, HSK Pro 2.0 | `33E4:3854` e PIDs de cada modelo | 🧪 | mouse.xyz via HaloBattery |
| **Endgame Gear** | XM2we | `3367:1961` | 🧪 | xm2we-linux via HaloBattery |
| **DAREU** | A950 (receptor Compx) | `260D:1074`, `1084` | 🧪 | MousePower via HaloBattery |
| **Fantech** / Redragon | Helios Go XD5 (cabo / receptor), Redragon Invader Pro | `25A7:FA7B`, `FA7C`, `FA7E` | 🧪 | xd5-go-web via HaloBattery |
| **VAXEE** | XE-S, E1 e outros modelos sem fio (receptores VXD) | `3057:*` (página `FF05`) | 🧪 | VAXEE web driver via HaloBattery |
| **ZOWIE** | EC-CW (receptor / cabo), U2, série DW | `04A5:8006`, `8005`, `8008`, `800A` | 🧪 | zowie-battery-tray via HaloBattery |
| **Finalmouse** | UltralightX (dongle) | `361D:0100` | 🧪 | XPanel via HaloBattery |
| **Keychron** | M5, receptores Ultra-Link 8K e Link-KM | `3434:D048`, `D028`, `D026` | 🧪 | keychron-battery-dkms via HaloBattery |
| **Pulsar** | X2 V2 / X2H / Xlite V3, X2 CrazyLight, X2N CrazyLight, TenZ, 8K Dongle Gen.2 / 8K Link (o modelo por trás do receptor é lido do mouse: ~40 modelos XS-1) | `3710:5406`, `5501`, `5504`, `3414`, `3415`, `3510`, `3554:F507`, `F508`, `F509` | 🧪 | vxe-mouse-battery, HaloBattery |
| Pulsar | X2 V3 Mini (SONiX, receptor 8K / cabo) | `3710:5403`, `3402` | 🧪 | pulsar-x3-python via HaloBattery |
| **VXE / ATK** | VXE R1 Pro / Pro Max / SE+, VXE MAD R, ATK X1 Pro / Ultimate, ATK Fire X 8K, A9 Ultimate / SE / Air+, Dragonfly A9 NB Ultra, U2 Ultra | `3554:F58A`, `F58C`, `F58E`, `F58F`, `373B:1272`, `1273`, `1085`, `104D`, `1040`, `103F`, `101A`, `1286`, `101B`, `1278`, `111A`, `11B6`, `11D9`, `10C9`, `1279`, `11F4` | 🧪 | vxe-mouse-battery, HaloBattery, Wireless-Device-Battery-Monitor (apenas fatos) |
| **LAMZU** | Atlantis V2, Atlantis / Thorn (4K) (receptor Compx) | `3554:F50D`, `F50F`, `F510` | 🧪 | HaloBattery |
| LAMZU | Maya X (dongle 8K / cabo) | `373E:001E`, `001C` | 🧪 | HaloBattery |
| **VGN** | Dragonfly 4K, F1 / F1 SE, F2 Pro Max / Ultra+ / Master, Y2 Ultra / Master / Pro Max, UFO Pro / Ultra | `3554:F505`, `F506`, `F503`, `FB50`, `F50B`, `FB3E`, `FB49`, `FB4A`, `FB4B`, `FB52`, `FB54`, `FB56`, `FB58` | 🧪 | HaloBattery, Wireless-Device-Battery-Monitor (apenas fatos) |
| VGN | Dragonfly F2 MasterGT / Turbo / Turbo+, 3 Mini SE+, 3 MasterGT, Y2 V2 MasterGT, F1 V2 SE+ | `391D:102D`, `1039`, `1A05`, `1A1A`, `1A2F`, `1A30`, `1A31`, `1A32` | 🧪 | Wireless-Device-Battery-Monitor (apenas fatos) |
| VGN | Dragonfly 3 Pro (protocolo AJ139) | `391D:1A03` | 🧪 | Wireless-Device-Battery-Monitor (apenas fatos) |
| **Zaopin** | Z2 4K, Z2 (1K) | `3554:F527`, `F526`, `F524` | 🧪 | HaloBattery |
| **Teevolution** | Terra Pro | `3554:F523`, `F520` | 🧪 | HaloBattery |
| **HATOR** | Quasar 3 PRO / Ultra / Ultima / 3WL / 3UL, Pulsar 3 Ultra / PRO | `379A:3328`, `0CEC`, `3319`, `0CF0`, `3308`, `3901`, `3904` | 🧪 | Wireless-Device-Battery-Monitor (apenas fatos) |
| **Redragon** | M991 / K1NG Max, M916 Pro / M913 (receptor Compx) | `3554:F5D5`, `F55D`, `F55E` | 🧪 | HaloBattery |
| **Corsair** | Sabre v2 Pro Ultralight / MG (receptor Compx) | `1B1C:2B2A`, `2B34` | 🧪 | HaloBattery, Wireless-Device-Battery-Monitor (apenas fatos) |
| **Hitscan** | Hyperlight (receptor 8K, 2.4 GHz e cabo; X e N com cabo) | `3770:0300`, `0200`, `0100`, `0136`, `0194` | 🧪 | HaloBattery, Wireless-Device-Battery-Monitor (apenas fatos) |
| Outras marcas Compx | Scyrox V6 / V8, Cougar Revenger Pro (4K), Kysona M600, Pwnage Symm 3, CHERRY XTRFY, ENDORFY LIV (Plus), HECATE (cabo), Dark Project, GravaStar Mercury, Kreo Anzu, Lofree Hypace, Ardor Gaming, Force One, IO Aurora, Red Square Kiro, DELUX, Akko, MpandaMouse, Monka | `3554:F5F7`, `F5F6`, `F5DF`, `F5DE`, `F5DC`, `F57C`, `F57D`, `3662:2012`, `046A:0330`, `3299:00A7`, `3738:00B0`, `35BB:D3FA`, `D3FC`, `D3FD` e outros `3554:*` | 🧪 | Wireless-Device-Battery-Monitor (apenas fatos), HaloBattery |
| Outros receptores Compx | Qualquer mouse `3554` / `373B` / `3710` / `391D` / `379A` com a coleção `FF02:0002` de 16–17 bytes (teclados AULA / `3554:FA09` são excluídos) | `3554:*`, `373B:*`, `3710:*`, `391D:*`, `379A:*` | 🧪 genérico | vxe-mouse-battery |
| **Ninjutso** | Sora V3, Ten / Ten Air | `093A:EB02`, `E010`, `EB01`, `E020` | 🧪 | HaloBattery, ninjutso-battery-tray |
| Ninjutso | Sora V2; **Sprime** PM1 (mesmo protocolo) | `1915:AE1C`, `AE11`; `1915:AC1C`, `AD8C`, `AC11`, `AC12`, `AC13` | 🧪 | NinjaForce web app, Sora_tray, Wireless-Device-Battery-Monitor (apenas fatos) |
| **Darmoshark** | N5, M3 PRO e outros com o "1K NRF Receiver" | `1915:0723`, `0725`, `0734`; cabo `073C`, `072D` | 🧪 | darmoshark-battery, Wireless-Device-Battery-Monitor (apenas fatos) |
| **ASUS** | ROG Gladius III (Wireless / Aimpoint / Eva 2), Chakram (X), Harpe Ace Aim Lab, Keris Wireless (Aimpoint / EVA), Spatha X, Pugio II, Strix Impact II Wireless, TUF M4 Wireless, TX Gaming Mouse (Mini) | `0B05:1A72`, `1A70`, `1B0C`, `1B0A`, `197F`, `197D`, `1A1A`, `1A18`, `1A94`, `1A92`, `1A68`, `1A66`, `1979`, `1977`, `19F4`, `1A8D`, `1AF5`, `1AF3`, `1C5A`, `1C57`, `1C56`, `18E5`, `18E3`, `1960`, `195E`, `1A59`, `1A57`, `1908`, `1906`, `1949`, `1947` | 🧪 | G-Helper (apenas fatos) via HaloBattery |
| **Cooler Master** | MM712, MM731 (receptor compartilhado / cabo) | `2516:01B7`, `0169`, `0167` | 🧪 | coolermaster-usb-protocol, MM731-Controller via HaloBattery |
| **CHERRY** | MX 3.0S Wireless (receptor / cabo) | `046A:00EA`, `00E3` | 🧪 | BatteryWatch via HaloBattery |
| **Machenike** | L7 Arctic / L7 Mix (receptor / cabo) | `248A:FF4C`, `FF4E` | 🧪 | app oficial L7 Mix via HaloBattery |
| **MSI** | VERSA PRO Wireless, VERSA 300 Elite Wireless, Clutch GM31 Lightweight Wireless | `0DB0:1FC6`, `9E22`, `0D3C`, `0D3B` | 🧪 | HaloBattery |
| **Bluetooth** | Mouses **e teclados** que o sistema já reconhece: Magic Mouse/Keyboard, Keychron, MX Keys, NuPhy, Lofree… (macOS `BatteryPercent`, Windows `DEVPKEY_Bluetooth_Battery`) | — | ✅ mecanismo nativo do macOS · 🧪 Windows | — |
| **Bateria HID padrão** | Qualquer mouse ou teclado que informe Battery Strength (`0x06:0x20`) ou Battery System (`0x85`) | qualquer | 🧪 genérico, somente leitura (só `GET_REPORT`) | USB HID Usage Tables |
| Keychron | Receptor **Link** (teclados): reconhecido, bateria ainda não suportada: [ajude no #2](https://github.com/Wachitugo/cheddar/issues/2) | `3434:D031` | 🔜 | — |
| Corsair | Dark Core RGB Pro SE, M65 RGB Ultra Wireless, M75 Wireless (protocolo "bragi") | `1B1C:1B7F`, `1BA6`, `1BB5`, `1BDC` | 🔜 | ckb-next / OpenLinkHub via HaloBattery |
| **MCHOSE** | L7 / M7 / A7 / K7 (bytes invertidos), G7 | `5253:*`, `A8A5:2255` | 🔜 | mchose-linux via HaloBattery |
| **Rapoo** | VT7, VT9 Pro (reports passivos) | `24AE:1413`, `4613`, `185A` | 🔜 | RAPOO HUB via HaloBattery |
| **G-Wolves** (protocolo antigo) | VUK, HT-S2, Fenrir Max, HTS Ultra, HTR, HSK Pro/Plus/Lite, ACE… | `33E4:*` | 🔜 | mouse.xyz via HaloBattery |
| Darmoshark (chip Telink `248A:FF**`), Darmoshark / Orbital Pathfinder V1 (`1915:0746`, `0747`), LAMZU Tachi (`37B0:000C`), Roccat / Turtle Beach | — | — | 🔜 | há protocolos documentados; faltam testes e PIDs confirmados |
| AJAZZ AJ139P V3 MAX (`A8A5:2266`), HyperX Pulsefire Haste 2 Pro 4K, MSI Clutch GM41 (`0DB0:0D4C`, `0D4B`, reports passivos), ASUS ROG OMNI / Harpe II, Mad Catz, Sharkoon, Marvo, Vaxee por PID | — | — | 🔜 | pedido não confirmado em hardware ou sem protocolo público |

¹ O receptor `3151:402D` também é usado pelo **AJ179 Pro** e pelo **Attack Shark R3**. O Cheddar os diferencia pelo nome do produto: "AJAZZ 2.4G 8K" aparece como AJ159 Pro e "2.4G Wireless Mouse" como Attack Shark R3. O modelo exato (AJ159 Pro vs AJ179 Pro) só pode ser lido com uma consulta de ID que o mouse responde quando está acordado; ela ainda não foi implementada.

² Só é consultada a coleção `FFFF:0002` dos receptores de mouse; receptores de teclado conhecidos são excluídos.

> [!NOTE]
> Os drivers experimentais vêm ativados. Se algum der problema, você pode desativá-los em **Preferências → Dispositivos**.

### Teclados

O Cheddar mostra teclados junto com os mouses (desde a 1.4.0), com ícone de teclado e um grupo **Teclados** em **Dispositivos**. Ele lê:

- **Teclados Bluetooth**: a bateria que o macOS ou o Windows já conhecem (a do menu Bluetooth), sem enviar nada ao teclado.
- **Teclados com a bateria HID padrão** (Battery Strength / Battery System), só com `GET_REPORT`.
- **Keychron 2.4 GHz** (receptor Link `3434:D031`): reconhecido, mas a bateria usa um protocolo próprio da Keychron e ainda não é suportada. Se você tem um, compartilhe `Cheddar --list --verbose` no [#2](https://github.com/Wachitugo/cheddar/issues/2).

Cada dispositivo pode ter seu próprio limite de bateria baixa (*Configurar… → Bateria* no macOS, *Configuração de dispositivos → Aviso de bateria baixa por dispositivo* no Windows). O Cheddar nunca altera as configurações de um teclado.

### Headsets

O Cheddar mostra headsets sem fio junto com os mouses e teclados (por enquanto só no macOS), com ícone de headset e um grupo **Headsets** em **Dispositivos**. Como os teclados, são **somente leitura**: o Cheddar só consulta a bateria e o estado de carga e nunca altera as configurações deles, por isso **Configurar…** só tem a aba **Bateria** (com limite próprio de bateria baixa).

- **HyperX Cloud II, Cloud Alpha e Cloud III S Wireless** (🧪): o headset informa a porcentagem e se está carregando.
- **HyperX Cloud Flight Wireless**: o headset informa a **tensão** da bateria, que o Cheddar converte em porcentagem. Ele não informa se está carregando, então o Cheddar detecta isso pela tensão, 5–10 s depois de você conectar o cabo. Durante a carga, a tensão é a do carregador e não indica o nível, então é mostrado o **último nível lido antes da carga** (ou `--` se ainda não houver nenhum).
- **Logitech G733, G933, G935, G533, G PRO, PRO X e PRO X 2** (🧪, dongle USB): o headset informa a tensão da bateria e se está carregando via HID++; o Cheddar converte a tensão em porcentagem com uma curva para cada família de modelos.

### Ajude a verificar seu mouse

Tem um dos mouses 🧪? Execute `--print` (veja [Linha de comando](#linha-de-comando)) e abra uma [issue de dispositivo](https://github.com/Wachitugo/cheddar/issues/new?template=new_device.yml) com o resultado. Se a leitura bater com a do software oficial, o driver passa para ✅.

## Plataformas

| Plataforma | Status | Download | Observações |
|---|---|---|---|
| **macOS 13+** (Apple Silicon e Intel) | ✅ Estável | [`Cheddar.dmg`](https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar.dmg) | Barra de menus e janela principal, ajustes por software, Medir DPI/polling |
| **Windows 10/11** (x64 e ARM64) | 🧪 Beta, sem teste em hardware | [`Cheddar-Setup.exe`](https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-Setup.exe) (instalador) · [`.zip` portátil](https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-Windows.zip) | Bandeja do sistema, mesmos drivers, Medir DPI/polling, [detalhes](windows/README.md) |

## Windows (beta)

O Cheddar também tem uma versão para **Windows**: um aplicativo com janela própria e ícone na bandeja do sistema com a bateria dos seus mouses, os **mesmos drivers** do macOS (somente leitura), aviso de bateria baixa, Medir DPI e polling rate com Raw Input, iniciar com o Windows, aviso de atualizações, os mesmos quatro idiomas e um modo linha de comando (`Cheddar.exe --print | more`, `--list`).

<p align="center"><img src="docs/images/windows-main.png" width="720" alt="Cheddar para Windows: a seção Dispositivos com um cartão por mouse"></p>

A janela tem uma barra lateral com **Dispositivos** (um cartão por mouse com a bateria, uma barra de nível que fica vermelha quando está baixa, se está carregando e a última leitura), **Ferramentas** (Medir DPI e polling rate), **Configuração de dispositivos** (ajustes de hardware e como ajudar a habilitá-los), **Preferências** e **Sobre**. Ela segue o tema claro/escuro do Windows e lembra o tamanho e a posição. Ao fechá-la, o Cheddar continua na bandeja (clique no ícone para reabrir) ou é encerrado, como você preferir; quando inicia com o Windows, fica só na bandeja.

**Sempre à vista:** a bateria aparece no botão do Cheddar na barra de tarefas (barra colorida + selo com o número) e no ícone da bandeja. Se o Windows esconder o ícone atrás da **^**, o Cheddar mostra como fixá-lo. Também há um widget experimental desenhado sobre a barra de tarefas (Preferências → Barra de tarefas).

<p align="center"><img src="docs/images/windows-taskbar.png" width="720" alt="O widget experimental de bateria ao lado da área de notificação, do mesmo tamanho do relógio"></p>

1. Baixe o instalador: [`Cheddar-Setup.exe`](https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-Setup.exe) (x64) ou [`Cheddar-Setup-arm64.exe`](https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-Setup-arm64.exe) (Windows em ARM).
2. Abra-o. Se aparecer **"O Windows protegeu o computador"** (SmartScreen), clique em **Mais informações → Executar assim mesmo**: o Cheddar ainda não tem uma assinatura paga da Microsoft.
3. Siga o assistente (English, Español, Português ou 简体中文). Ele instala **só para o seu usuário, sem permissões de administrador**, em `%LOCALAPPDATA%\Programs\Cheddar`, adiciona o Cheddar ao **menu Iniciar** e, se você quiser, um atalho na área de trabalho e **iniciar com o Windows**.
4. O Cheddar abre a janela quando o instalador termina. Depois, abra-o pelo **menu Iniciar**; o ícone também fica ao lado do relógio (ou na seta **^**).

Para atualizar, execute o novo instalador: ele fecha o Cheddar e o substitui, mantendo suas preferências. Para desinstalar: **Configurações → Aplicativos → Aplicativos instalados → Cheddar → Desinstalar**.

**Versão portátil:** se preferir não instalar nada, baixe [`Cheddar-Windows.zip`](https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-Windows.zip) ([ARM64](https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-Windows-arm64.zip)), descompacte e abra `Cheddar.exe`. É um único `.exe` autocontido: não instala .NET nem drivers.

> ⚠️ **Beta sem teste em hardware:** compila e passa nos testes no GitHub Actions, mas ainda não rodou com mouses reais. Se você tem Windows, siga o [guia para testers](docs/WINDOWS-BETA-TESTING.pt-BR.md) (10 min) e conte como foi. O guia também explica como **capturar o protocolo** do programa oficial do seu mouse com Wireshark + USBPcap para que o Cheddar aprenda a configurá-lo.

Mais informações técnicas: [windows/README.md](windows/README.md).

## Instalação

### Requisitos

- macOS 13 Ventura ou posterior
- Mac com Apple Silicon ou Intel

### Instalar o app (recomendado)

1. **Baixe o [Cheddar.dmg](https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar.dmg)**: é sempre a versão mais recente.
2. Abra e **arraste o Cheddar para a pasta Aplicativos**.
3. **Na primeira vez**, o macOS vai bloqueá-lo porque o Cheddar não é notarizado pela Apple (é um projeto gratuito, sem Developer ID pago). Para abri-lo, escolha uma destas opções:
   - **Clique com o botão direito** (ou Control + clique) no Cheddar em Aplicativos → **Abrir** → **Abrir**.
   - Ou vá em **Ajustes do Sistema → Privacidade e Segurança** e clique em **Abrir Mesmo Assim** ao lado do aviso do Cheddar.
   - Ou, no Terminal:

     ```sh
     xattr -dr com.apple.quarantine /Applications/Cheddar.app
     ```

Depois, o ícone do mouse aparece na barra de menus. Para abri-lo automaticamente, ative **Preferências → Abrir ao iniciar sessão**.

> [!TIP]
> Prefere um zip? Baixe o [Cheddar-macOS.zip](https://github.com/Wachitugo/cheddar/releases/latest/download/Cheddar-macOS.zip), descompacte e mova o app para Aplicativos. Os passos para abri-lo na primeira vez são os mesmos.

### Para desenvolvedores: compilar a partir do código

Você precisa das Xcode Command Line Tools (`xcode-select --install`). Não é preciso o Xcode completo.

```sh
git clone https://github.com/Wachitugo/cheddar.git
cd cheddar
make install      # compila, copia para /Applications e abre
```

| Comando | O que faz |
|---|---|
| `make build` | Compila `build/Cheddar.app` (universal) |
| `make run` | Compila e abre o app |
| `make test` | Executa os testes dos drivers e a verificação das traduções |
| `make install` / `make uninstall` | Instala em `/Applications` ou remove junto com as preferências |
| `make dmg` | Gera `dist/Cheddar.dmg` (com fundo e atalho para Aplicativos) |
| `make dist` | Gera `dist/Cheddar-macOS.zip` |
| `make release` | Gera os dois, com os nomes estáveis usados nos links de download |
| `make icon` / `make previews` | Regenera o ícone e as imagens do README |

## Uso

Abra o app: a [janela principal](#janela-principal) se abre, o Cheddar aparece no Dock e um mouse com a porcentagem aparece na barra de menus. Ao clicar nesse ícono, abre-se um menu compacto com:

- **Um cartão por mouse**, com o nível, se está carregando e quando foi lido. O link **Configurar…** abre a configuração do mouse na janela principal.
- **Abrir o Cheddar** (⌘O).
- **Atualizar agora** (⌘R).
- **Medir DPI…** (⌘D) e **Preferências…** (⌘,), que abrem essas seções da janela principal.
- **Verificar atualizações…**
- **Sair do Cheddar** (⌥⌘Q), a única forma de encerrar de verdade (veja abaixo).

A bateria é lida ao abrir o app, ao abrir o menu, quando o Mac desperta e no intervalo que você escolher.

## Janela principal

<p align="center"><img src="docs/images/mac-main.png" width="720" alt="Janela principal do Cheddar no macOS: a seção Dispositivos com um cartão por mouse"></p>

Desde a 1.3.0, o Cheddar no macOS também tem uma janela, como a versão para Windows. A barra lateral tem:

- **Dispositivos**: um cartão grande por mouse com a bateria, barra de nível (laranja quando está ficando baixa, vermelha abaixo do limite), estado de carga, última leitura, status **Verificado** ou **Experimental** e um botão **Configurar…**.
- **Ferramentas**: [Medir DPI](#medir-dpi) e polling rate.
- **Configuração de dispositivos**: os [ajustes por software](#ajustes-por-software) e os ajustes de hardware de cada mouse.
- **Preferências** e **Sobre** (versão, atualizações, Ko-fi e testadores da comunidade).

A janela lembra o tamanho e a posição e segue a aparência clara/escura. **Fechá-la nunca encerra o Cheddar**: ele continua lendo a bateria pela barra de menus. Além disso, **⌘Q** (e **Encerrar** no Dock) só fecha a janela e mantém o Cheddar na barra de menus (por padrão ele também sai do Dock); na primeira vez, um balão sob o ícone da barra lembra você disso. Para encerrar de verdade, use **Sair do Cheddar** no menu da barra de menus. Encerrar a sessão, reiniciar ou desligar, e os instaladores, continuam fechando o Cheddar normalmente. Prefere o comportamento clássico? Desative **⌘Q mantém o Cheddar na barra de menus** em *Preferências → Geral*.

**Ícone no Dock** (*Preferências → Geral → Dock*):

| Opção | Comportamento |
|---|---|
| **Só com a janela aberta** (padrão) | O ícone aparece ao abrir a janela e some ao fechá-la (ou com ⌘Q); o Cheddar continua funcionando na barra de menus. |
| **Sempre** | O Cheddar continua no Dock mesmo com a janela fechada. Clique no ícone para abrir a janela; com o botão direito você vê a bateria do mouse principal, **Abrir o Cheddar** e **Atualizar agora**. |
| **Nunca** | Só a barra de menus, como o Cheddar 1.2. Abra a janela pelo menu (⌘O). |

Com **Mostrar bateria baixa no ícone do Dock** (ativado por padrão), o ícone do Dock mostra um indicador com a porcentagem do mouse principal quando ela está no limite de bateria baixa ou abaixo dele e o mouse não está carregando.

O macOS só mantém o ícone de um app no Dock depois de encerrá-lo se o app estiver fixado. Clique em **Manter no Dock** em *Preferências → Geral → Dock* (aparece quando o ícone no Dock está em **Sempre**) para fixar o Cheddar, ou em **Remover do Dock** para desafixá-lo. O Dock é recarregado por um segundo; o Cheddar nunca altera o Dock por conta própria.

Quando o Cheddar inicia com a sessão (ou com `--background`), ele não abre a janela: aparece na barra de menus (e no Dock, se estiver em **Sempre**). Abrir o Cheddar de novo pelo Finder ou Spotlight traz a janela para a frente.

<details><summary>Modo escuro</summary>

<p align="center"><img src="docs/images/mac-main-dark.png" width="720" alt="Janela principal do Cheddar no modo escuro"></p>
</details>

## Animação de abertura

<p align="center"><img src="docs/images/splash.gif" alt="Animação de abertura do Cheddar" width="320"></p>

Ao abrir o Cheddar (macOS e Windows), o ícone se enche de queijo enquanto termina a primeira leitura de bateria (1–2 s). Um clique ou <kbd>Esc</kbd> pula a animação, ela não aparece quando o Cheddar inicia com o sistema, respeita **Reduzir movimento** e pode ser desativada em **Preferências → Geral**.

## Preferências

| Seção | Opção |
|---|---|
| **Dispositivos** | Lista de mouses detectados (marca, VID:PID, driver, status), mouse exibido na barra (automático = o de menor bateria) e drivers experimentais ativados ou não |
| **Geral** | Abrir ao iniciar sessão, animação de abertura, intervalo de atualização (30 s, 1, 2 ou 5 min) e [idioma](#idiomas) |
| **Dock** | [Ícone no Dock](#janela-principal): só com a janela aberta (padrão), sempre ou nunca; e mostrar bateria baixa no ícone do Dock |
| **Barra de menus** | Estilo do ícone (mouse com nível, símbolo do sistema ou somente texto) e mostrar ou ocultar a porcentagem |
| **Bateria baixa** | Limite (5–50 %) e notificação. Vermelho abaixo do limite e laranja abaixo do dobro |
| **Atualizações** | Verificar atualizações automaticamente (ativado por padrão), data da última verificação e botão *Verificar agora* |

## Idiomas

O Cheddar está disponível em **English**, **Español**, **Português (Brasil)** e **简体中文**. Por padrão ele segue o idioma do sistema (e usa inglês quando não há tradução). Para escolher outro, vá em **Preferências → Geral → Idioma** e clique em **Reiniciar o Cheddar**. A beta para Windows tem a mesma opção nas Preferências.

O modo linha de comando (`--print`, `--list`…) está sempre em inglês, para que a saída colada nas issues seja igual para todos. Quer adicionar ou melhorar uma tradução? Veja o [CONTRIBUTING.pt-BR.md](CONTRIBUTING.pt-BR.md#traduções).

## Atualizações

O Cheddar verifica se há uma versão nova **ao abrir e uma vez por dia** (também quando o Mac desperta, se já tiverem passado 24 h). Quando há:

- **🎉 Atualização disponível: vX.Y.Z** aparece no topo do menu, e um pontinho aparece no ícone da barra.
- Ao clicar, abre-se uma janela com as novidades e os botões **Baixar** (baixa o `.dmg`), **Mais tarde** e **Pular esta versão**.
- Se as notificações estiverem permitidas, você recebe **um único aviso** por versão.

Para instalar, abra o `.dmg` baixado e arraste o Cheddar para Aplicativos, substituindo a versão anterior. Você também pode verificar manualmente com **Verificar atualizações…** no menu.

> 🔒 **Privacidade:** esta é a única conexão do Cheddar com a internet. Ele só consulta `https://api.github.com/repos/Wachitugo/cheddar/releases/latest`, sem cookies nem identificadores, e nunca envia dados sobre você ou seu mouse. Dá para desativar em *Preferências → Atualizações → Verificar atualizações automaticamente*.

> 👀 Prefere saber pelo GitHub? Clique em **Watch → Custom → Releases** no repositório.

## Medir DPI

Seu mouse não tem software para Mac e você não sabe em que DPI ele está? Abra **Medir DPI…** pelo menu (⌘D) ou em **Configurar… → Desempenho**:

1. Escolha o mouse (ou "Todos os mouses") e a distância: 5, 10 ou 15 cm, ou 2, 4 ou 6 polegadas.
2. Coloque uma régua ao lado do mouse, clique em **Começar** e deslize-o em linha reta por essa distância.
3. Clique em **Terminar** (ou Return / Espaço). O Cheddar mostra o DPI arredondado em passos de 50 e o valor exato.

Faça **3 medições**: o Cheddar mostra a média e avisa se elas diferem mais de 5 %.

**Como funciona.** O Cheddar soma as contagens brutas que o sensor envia (eixos X/Y do report HID) e as divide pelas polegadas percorridas. Essas contagens não passam pela aceleração do ponteiro do macOS, então o resultado é o DPI real do mouse. A ferramenta **só mede: não muda o DPI**. Mouses com *angle snapping* ou *motion sync* podem variar ±3 %.

**Permissão.** Para ler esse movimento bruto, o macOS exige a permissão **Monitoramento de Entrada** (*Ajustes do Sistema → Privacidade e Segurança → Monitoramento de Entrada*). O Cheddar só a pede quando você usa a ferramenta, abre o mouse apenas durante a medição, não o "captura" (o ponteiro continua se movendo normalmente) e nunca lê o teclado nem guarda nada além do último DPI medido de cada mouse.

## Linha de comando

```sh
APP=/Applications/Cheddar.app/Contents/MacOS/Cheddar

$APP --print   # lê a bateria de todos os mouses compatíveis
# [Verified] AJAZZ AJ159 Pro (AJAZZ / Attack Shark, 3151:402D): 100%

$APP --list    # lista todas as coleções HID (para informar mouses novos)
# VID:PID    Page:Usage  Transport   Driver                 Product · Interface collections
# 3151:402D  FFFF:0002   USB         ajazz-sonix-8k         AJAZZ 2.4G 8K · Collections: FFFF:0002, …

$APP --list --verbose   # também imprime o report descriptor de cada interface em hexadecimal

$APP --measure-dpi 10   # mede o DPI movendo o mouse 10 cm (Enter para começar e terminar)
# DPI ≈ 800 (exact: 803)

$APP --check-updates   # mostra a versão local, a última publicada e se há atualização
```

A saída da linha de comando está sempre em inglês (veja [Idiomas](#idiomas)).

> [!NOTE]
> `--measure-dpi` precisa que o seu app de terminal (Terminal, iTerm…) tenha a permissão *Monitoramento de Entrada*.

## Ajustes por software

Como a maioria dos fabricantes não tem software para Mac, o Cheddar inclui **ajustes que funcionam com qualquer mouse**, porque são aplicados pelo macOS, sem o protocolo do fabricante. Eles ficam em **Preferências → Mouse** e na aba **Ajustes do Cheddar** de **Configurar…**. Valem enquanto o Cheddar estiver aberto, e **Restaurar padrões do sistema** deixa tudo como estava.

| Ajuste | O que faz | Permissão |
|---|---|---|
| 📏 **Medir DPI** | DPI real do sensor com uma régua ([detalhes](#medir-dpi)) | Monitoramento de Entrada |
| 📈 **Medir polling rate** | Reports por segundo enquanto você move o mouse em círculos por 3 s (média, pico e frequência padrão mais próxima) | Monitoramento de Entrada |
| 🎯 **Desativar aceleração** | Movimento 1:1, ideal para jogos | — |
| 🎚️ **Aceleração e sensibilidade** | Curva de aceleração do macOS (0–3) e multiplicador de sensibilidade (×0,25 – ×4) | — |
| 🖱️ **Botões** | Botão 3 (roda), 4 e 5 (laterais) → Voltar, Avançar, Mission Control, Mostrar mesa, Launchpad, Alternar app, atalho de teclado personalizado ou Desativar. Por padrão, 4 = Voltar e 5 = Avançar | Acessibilidade |
| 🔃 **Rolagem** | Inverter a direção **só no mouse** (o trackpad não muda), velocidade (×0,5 – ×5) e rolagem linear de N linhas sem suavização nem aceleração | Acessibilidade |

**Por que cada permissão:**

- **Monitoramento de Entrada:** usado pelas medições para ler as contagens brutas do sensor. Só é pedido ao medir, e o mouse só é aberto durante a medição.
- **Acessibilidade:** o macOS exige para modificar cliques e rolagem (um `CGEventTap`). O Cheddar só intercepta os botões extras e a roda, nunca o teclado. Se você remover a permissão, o tap se desliga sozinho e o mouse volta ao normal.
- Aceleração e sensibilidade não pedem permissões: usam `IOHIDServiceClientSetProperty`, a API pública do IOKit com que o macOS aplica a própria preferência de velocidade do mouse.

> [!NOTE]
> Botões e rolagem valem para **todos os mouses**: o macOS não informa de forma confiável qual mouse enviou cada clique. A rolagem distingue a roda (eventos discretos) do trackpad e do Magic Mouse (eventos contínuos). A sensibilidade muda a resolução que o macOS assume para o mouse; se não tiver efeito no seu modelo, mude o DPI do mouse.

## Configuração do mouse por hardware (em desenvolvimento)

Os ajustes guardados **na memória do mouse** precisam do protocolo do fabricante:

| | Por software (qualquer mouse) | Por hardware (conforme o modelo) |
|---|:--:|:--:|
| Aceleração e sensibilidade do ponteiro | ✅ | — |
| Botões extras e atalhos | ✅ (enquanto o Cheddar estiver aberto) | 🔜 na memória do mouse |
| Rolagem (inverter, velocidade, linear) | ✅ | — |
| Medir DPI e polling rate | ✅ | — |
| Estágios de DPI, polling rate | — | 🔜 |
| LOD, debounce, angle snapping, ripple, motion sync | — | 🔜 |
| Tempo de repouso, RGB, perfis | — | 🔜 |

> [!WARNING]
> **Ainda não há nenhum modelo com configuração de hardware habilitada.** Em **Configurar…**, cada ajuste indica *"Requer o protocolo do fabricante"* e se há um *protocolo documentado, não verificado* para esse modelo ou nenhum. Ao lado de DPI e polling rate aparecem o valor medido e um botão **Medir**.

Por quê? O **AJ159 Pro com o receptor `3151:402D` não responde ao protocolo de configuração documentado** para outros modelos AJAZZ (só responde à consulta de bateria). Enviar comandos não verificados pode desconfigurar o mouse. Para habilitar, é preciso uma **captura do software oficial** fazendo cada mudança. Veja como em [Capturar um protocolo](CONTRIBUTING.pt-BR.md#capturar-um-protocolo).

## Como funciona

1. Um `IOHIDManager` enumera os dispositivos HID **sem abri-los**, por isso a permissão de *Monitoramento de Entrada* não é necessária, e avisa quando eles são conectados ou desconectados.
2. Cada coleção é comparada com os drivers registrados (`DriverRegistry`), verificando todos os usage pairs da interface, e não só o primário. O primeiro driver que a reconhece fica com ela, e as coleções do mesmo receptor são agrupadas para não duplicar o mouse.
3. O driver abre **só** a coleção de que precisa (normalmente uma interface *vendor*) e faz uma **consulta de estado**: um feature report, um output report com resposta ou a escuta passiva dos reports que o receptor já envia.
4. As leituras são feitas numa fila em segundo plano com timeouts curtos, então um mouse dormindo nunca trava o app.

Em [docs/PROTOCOL.md](docs/PROTOCOL.md) (em inglês) está o protocolo de cada família de receptores, com exemplos de frames reais.

## Solução de problemas

<details>
<summary><b>A barra mostra <code>--</code></b></summary>

- Verifique se o receptor está conectado e o mouse ligado. Mova o mouse para acordá-lo e clique em **Atualizar agora**.
- Execute `--list`. Se o seu receptor aparece sem driver (`-`), seu mouse ainda não é compatível: [informe](https://github.com/Wachitugo/cheddar/issues/new?template=new_device.yml).
- Se for um driver 🧪, confira se **Usar drivers experimentais** está ativado.
</details>

<details>
<summary><b>O número aparece esmaecido</b></summary>

O mouse está em repouso ou desligado, e o app mostra a última leitura conhecida. Volta ao normal assim que o mouse responder.
</details>

<details>
<summary><b>O macOS diz que o app "não pode ser aberto" ou "está danificado"</b></summary>

É o Gatekeeper, porque o app não é notarizado pela Apple. Execute `xattr -dr com.apple.quarantine /Applications/Cheddar.app` ou abra-o com clique direito → **Abrir**.
</details>

<details>
<summary><b>O botão "Permitir" não faz nada / perdi as permissões depois de atualizar</b></summary>

O macOS mostra o pedido de uma permissão **uma única vez**. Se você já respondeu antes, ou se a assinatura do app mudou (acontece ao atualizar uma versão assinada *ad-hoc*), o botão não mostra nada. O Cheddar então abre os **Ajustes do Sistema** e mostra os passos:

1. Vá em **Ajustes do Sistema → Privacidade e Segurança → Monitoramento de Entrada** (para Medir DPI/polling) ou **Acessibilidade** (para botões e rolagem).
2. Ative o **Cheddar** na lista. Se ele não aparecer, clique em **+** e escolha `Cheddar.app` em Aplicativos (o botão **Mostrar o Cheddar no Finder** do aviso deixa o app à mão para arrastar).
3. Se já estava ativado, **remova com −** e adicione de novo: a entrada antiga pertence à versão anterior.
4. Se o macOS pedir, clique em **Reiniciar o Cheddar**.

Se desligar e ligar não resolver (acontece com frequência ao atualizar da 1.0 ou 1.1), redefina a permissão pelo **Terminal** e tente de novo:

```sh
tccutil reset ListenEvent io.github.wachitugo.cheddar     # Monitoramento de Entrada
tccutil reset Accessibility io.github.wachitugo.cheddar   # Acessibilidade
```

Depois abra o Cheddar de novo e clique em **Permitir**: o pedido do macOS aparece outra vez.

O aviso se atualiza sozinho quando você volta ao app. As versões publicadas com assinatura estável mantêm as permissões ao atualizar (veja o [CONTRIBUTING](CONTRIBUTING.pt-BR.md#assinatura-estável-e-permissões)).
</details>

<details>
<summary><b>"Abrir ao iniciar sessão" não funciona</b></summary>

Mova o app para `/Applications` antes de ativar. Se movê-lo depois, desative e ative de novo. Você também pode conferir em **Ajustes do Sistema → Geral → Itens de Início**.
</details>

<details>
<summary><b>A porcentagem não bate com a do software oficial</b></summary>

Alguns receptores informam a carga em passos (de 10 % ou 25 %) ou a congelam enquanto o mouse carrega. Se a diferença for grande, abra um [bug](https://github.com/Wachitugo/cheddar/issues/new?template=bug_report.yml) com a saída de `--print`.
</details>

## Roadmap

- [x] Leitura de bateria multimarca com detecção a quente
- [x] Aviso de bateria baixa, preferências e início de sessão
- [x] Arquitetura de configuração (`ConfigurableDriver`, janela por dispositivo)
- [x] Aviso de atualizações
- [x] Versão para Windows (beta): bandeja do sistema, mesmos drivers, Medir DPI/polling
- [x] App e documentação em English, Español, Português e 简体中文
- [ ] Verificar em hardware os drivers 🧪 (Attack Shark, Logitech, Razer e outras variantes da AJAZZ)
- [ ] Estado de carga no receptor AJAZZ 2.4G 8K (o byte candidato foi identificado, mas falta confirmar)
- [ ] Mais marcas: Corsair, MCHOSE, Rapoo, G-Wolves (protocolo antigo)… ([contribuições bem-vindas](CONTRIBUTING.pt-BR.md))
- [ ] Verificar a beta para Windows em hardware real ([guia para testers](docs/WINDOWS-BETA-TESTING.pt-BR.md))
- [ ] Histórico e gráfico de descarga
- [ ] Assinatura e notarização com Apple Developer ID
- [ ] **Configuração de dispositivos** (DPI, polling rate, botões, RGB, LOD…). Está **desabilitada de propósito**: gravar comandos não verificados pode desconfigurar o mouse. Cada recurso será habilitado por modelo somente quando o protocolo tiver sido capturado do driver oficial e testado em hardware real.

## Contribuir

Contribuições são bem-vindas, principalmente **drivers novos**, **verificações** dos experimentais e **traduções**!

- Leia o [guia de contribuição](CONTRIBUTING.pt-BR.md) e o [Código de Conduta](CODE_OF_CONDUCT.md).
- Para adicionar uma marca, siga o [docs/ADDING_A_DRIVER.pt-BR.md](docs/ADDING_A_DRIVER.pt-BR.md).
- Para relatar um problema de segurança, consulte o [SECURITY.md](SECURITY.md).

## Testadores da comunidade

Obrigado a quem testou o Cheddar no próprio hardware e transformou um driver 🧪 em ✅:

| Testador | Dispositivo | Plataforma | Relato |
|---|---|---|---|
| [@FCollante](https://github.com/FCollante) | Attack Shark X8 Plus (receptor Xenta `1D57:FA60`) | macOS | [#1](https://github.com/Wachitugo/cheddar/issues/1) |

Tem um mouse 🧪? [Ajude a verificá-lo](#ajude-a-verificar-seu-mouse) e seu nome aparecerá aqui.

## Créditos

O Cheddar **reimplementa** protocolos que outros projetos documentaram publicamente. **Nenhum código foi copiado** deles; só foram usadas as descrições dos formatos de mensagem:

| Projeto | Licença | Contribuição |
|---|---|---|
| [Aiacos/ajazz-control-center](https://github.com/Aiacos/ajazz-control-center) | GPL-3.0 | Consulta `0xF7` dos receptores AJAZZ "2.4G 8K" |
| [Rafael-Ibarra-Beltran/aj159-battery-plasmoid](https://github.com/Rafael-Ibarra-Beltran/aj159-battery-plasmoid) | MIT | Feature report `0x0C` dos receptores AJAZZ Compx |
| [Khabarovsk6000/Ajazz-AJ159P-Linux](https://github.com/Khabarovsk6000/Ajazz-AJ159P-Linux) | MIT | Consulta `0x10` e frames `C0` do receptor XCTECH |
| [Attack-Shark-Battery-KDE](https://gitlab.com/kxinha/Attack-Shark-Battery-KDE) e [daeoxide/attackshark-battery-windows](https://github.com/daeoxide/attackshark-battery-windows) | MIT | Frames passivos `03 MM 40 ST NN` da Attack Shark |
| [Solaar](https://github.com/pwr-Solaar/Solaar) | GPL-2.0 | Referência (apenas fatos) das features de bateria HID++ 2.0, dos registradores HID++ 1.0, dos PIDs de receptores Logitech e das flags de `0x1F20` ADC Measurement dos headsets Logitech G |
| [openrazer](https://github.com/openrazer/openrazer) | GPL-2.0 (driver) | Formato (apenas fatos) dos reports de 90 bytes da Razer, PIDs e transaction IDs |
| [qu1ncky/BatteryTray](https://github.com/qu1ncky/BatteryTray) | MIT | Lista de receptores Rongyuan e significado dos bytes da consulta `0xF7` |
| [krisgfx9/Wireless-Device-Battery-Monitor](https://github.com/krisgfx9/Wireless-Device-Battery-Monitor) | GPL-3.0 (apenas fatos) | Consulta de ID de modelo dos receptores Rongyuan (AJ159 / AJ179) |
| [vamyane/MousePower](https://github.com/vamyane/MousePower) | MIT | Variante DAREU (feature `0x08` → input `0x09`) |
| [qu1ncky/BatteryTray](https://github.com/qu1ncky/BatteryTray) | MIT | Tabela de modelos Xenta (X8 SE `02`, X8 Plus `06`, X8 Pro `08`…), PIDs com cabo e a coleção `FF00:0001` do receptor `FA65` |
| [MoFeng2223/BrimDeck](https://github.com/MoFeng2223/BrimDeck) | Apache-2.0 | Receptor `1D57:FA62` e tabela de modelos Attack Shark |
| [LaRataRene/rescue-whale](https://github.com/LaRataRene/rescue-whale) | MIT | Protocolo Compx do Attack Shark X8 Ultra (`3554:FB43`/`FB44`) |
| [ferloom](https://github.com/ferloom/Wireless-Device-Battery-Monitor) e [krisgfx9](https://github.com/krisgfx9/Wireless-Device-Battery-Monitor) Wireless-Device-Battery-Monitor | GPL-3.0 (apenas fatos) | Frames reais do X8 Pro e do X8 SE usados nos testes |
| [flozz/rivalcfg](https://github.com/flozz/rivalcfg) | WTFPL | Comandos de bateria `0x92`/`0xD2` e `AA 01` da SteelSeries e seus PIDs |
| [3F3Feng/trafficmonitor-mousemonitor](https://github.com/3F3Feng/trafficmonitor-mousemonitor) | MIT | Coleção `0xFFC0` e decodificação do nível na SteelSeries |
| [okms/haste-control](https://github.com/okms/haste-control) | MIT | Protocolo do HyperX Pulsefire Haste Wireless (heartbeat `0x51`), verificado no macOS |
| [werquess/ajazz-aj139-macos](https://github.com/werquess/ajazz-aj139-macos) | MIT | Protocolo do AJAZZ AJ139 V2 MC (`PROTOCOL.md`, comando `0x30`) |
| [OpenMouse-Project/mouse-protocol](https://github.com/OpenMouse-Project/mouse-protocol) | AGPL-3.0 (apenas fatos) | Leitura `0B 13` dos receptores AJAZZ AJ200 / AJ200P |
| [ferloom/Wireless-Device-Battery-Monitor](https://github.com/ferloom/Wireless-Device-Battery-Monitor) | GPL-3.0 (apenas fatos) | PIDs e nomes de receptores Compx (VGN, ATK, HATOR, Scyrox…), Darmoshark M3 PRO, Ninjutso Ten / Sora V2, AJ179 V2 MAX (checksum e link), Hitscan, HyperX |
| [mohammed-just/attack-shark-r6-cli](https://github.com/mohammed-just/attack-shark-r6-cli) | GPL-2.0 (apenas fatos) | Consulta Sinowealth dos Attack Shark R6 / R8 / R5 / M5 Ultra |
| [santeri3700/hyperx_pulsefire_dart_reverse_engineering](https://github.com/santeri3700/hyperx_pulsefire_dart_reverse_engineering) | CC0-1.0 | Consulta de bateria do HyperX Pulsefire Dart |
| [seerge/g-helper](https://github.com/seerge/g-helper) | GPL-3.0 (apenas fatos) | Comando `12 07` dos mouses ASUS ROG / TUF |
| [HeyOkay/HaloBattery](https://github.com/HeyOkay/HaloBattery) | MIT | Notas de protocolo e confirmações em hardware: HyperX Haste 2, Glorious, LAMZU, Pulsar/VXE/ATK/VGN/Zaopin/Teevolution, Ninjutso Sora V3, Darmoshark, SteelSeries, WLmouse, G-Wolves, Endgame Gear, DAREU, Fantech, VAXEE, ZOWIE, Finalmouse, Keychron, receptores Logitech, tabela de modelos Pulsar (customer id 87), Pulsar X2 V3, Attack Shark R5/R6/R8/M5 Ultra, ASUS, Cooler Master, CHERRY, Machenike e MSI (cada fonte cita sua origem) |
| [sizzlins/vxe-mouse-battery](https://github.com/sizzlins/vxe-mouse-battery) | MIT | Pacote Compx de 16 bytes (report `0x08`) e seu checksum, verificado no VXE R1 PRO |
| [Ryu-CZ/hid-glorious-battery](https://github.com/Ryu-CZ/hid-glorious-battery) e [korkje/mxw](https://github.com/korkje/mxw) | GPL-2.0 / — | Consulta `00 00 02 02 00 83` da Glorious (Sinowealth) |
| [ayasaki-exs/darmoshark-battery](https://github.com/ayasaki-exs/darmoshark-battery) | GPL-2.0 | Consulta de energia e formatos de resposta da Darmoshark (Nordic) |
| [LennardKittner/HyperHeadset](https://github.com/LennardKittner/HyperHeadset) | MIT | Consultas de bateria e de carga dos headsets HyperX Cloud Flight, Cloud II, Cloud Alpha e Cloud III S Wireless, e a tabela de tensões do Cloud Flight |
| [kondinskis/hyperx-cloud-flight](https://github.com/kondinskis/hyperx-cloud-flight) e [srn/hyperx-cloud-flight-wireless](https://github.com/srn/hyperx-cloud-flight-wireless) | MIT | Report de bateria do HyperX Cloud Flight Wireless (`21 FF 05`, milivolts) |
| [Sapd/HeadsetControl](https://github.com/Sapd/HeadsetControl) | GPL-3.0 (apenas fatos) | Conferência dos protocolos dos headsets HyperX; PIDs e curvas de tensão dos headsets Logitech G |

> [!IMPORTANT]
> Este projeto **não é afiliado nem endossado** pela AJAZZ, Attack Shark, Logitech, Razer, SteelSeries, HyperX, Glorious, Pulsar, LAMZU, VXE, ATK, VGN, Zaopin, Teevolution, Ninjutso, Darmoshark, WLmouse, G-Wolves, Endgame Gear, DAREU, Fantech, Redragon, VAXEE, BenQ ZOWIE, Finalmouse, Keychron, Corsair, MCHOSE, Rapoo ou Apple. As marcas mencionadas pertencem aos seus respectivos donos.

## 💖 Apoie o projeto

O Cheddar é **gratuito e open source**, e vai continuar assim. Ele nasceu porque eu queria ver a bateria do meu mouse no Mac e não existia nada parecido. Se ele também é útil para você, estas são formas de apoiar (quase todas sem dinheiro):

- ⭐ **Dê uma estrela ao repositório**: ajuda outras pessoas com Mac a encontrá-lo.
- 🖱️ **Informe seu mouse** com `--list`, mesmo que ainda não seja compatível. Cada relato aproxima um driver novo.
- 🧪 **Teste um driver experimental** e conte se a leitura bate com a oficial.
- 🌍 **Melhore uma tradução** ou adicione um idioma novo.
- 🛠️ **Contribua com um driver** ou uma melhoria ([como começar](CONTRIBUTING.pt-BR.md)).
- 📣 **Compartilhe** na sua comunidade de mouses ou de Mac.

E se quiser apoiar com um café, muito obrigado! Ajuda a comprar mouses de outras marcas para testar e adicionar suporte:

<p align="center">
  <a href="https://ko-fi.com/wachitugo"><img src="https://ko-fi.com/img/githubbutton_sm.svg" alt="Me pague um café no Ko-fi"></a>
</p>

## Licença

[MIT](LICENSE) © 2026 Wachitugo
