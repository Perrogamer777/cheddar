# Battery protocols

This document describes how Cheddar queries the battery for each receiver family.
Every driver is **read-only**: it sends status queries and never configuration commands.

Notation: bytes are in hexadecimal. "Feature report" and "output report" refer to the HID report types
(`IOHIDDeviceSetReport`/`IOHIDDeviceGetReport` on macOS).

On macOS a USB interface may contain several top-level collections; `IOHIDDevice` only reports the first one as
its primary usage. Drivers therefore match against **every usage pair of the interface** (`HIDDeviceInfo.has(page:usage:)`),
not only the primary one. `Cheddar --list` prints all of them and `--list --verbose` adds the report descriptor.

---

## AJAZZ "2.4G 8K" (VID `0x3151`, SONiX chip) · ✅ verified

Verified with an **AJAZZ AJ159 Pro** and the `3151:402D` receiver ("AJAZZ 2.4G 8K") on macOS 26.

### Observed HID descriptor

The receiver exposes three collections:

| Usage page / usage | Use | Reports |
|---|---|---|
| `0x0001 / 0x0002` | Mouse (buttons, X/Y, wheel) | 7-byte input, no report ID |
| `0x000C / 0x0001` | Consumer control + keyboard + **vendor `0xFFFF` with report ID 5** (3-byte input) | Report IDs 3, 2, 7 and 5 |
| `0xFFFF / 0x0002` | **Vendor control channel** | 64-byte feature, **no report ID** |

Descriptor of the control collection:

```
06 FF FF  09 02  A1 01  09 02  15 80  25 7F  95 40  75 08  B1 02  C0
```

### Read sequence

1. `SET_FEATURE` with report ID `0x00` and 64 bytes: `F7 00 00 … 00`.
   This is the status query ("heartbeat") the official software sends about once per second. It makes the
   receiver poll the mouse over 2.4 GHz and update its status report.
2. Wait ~40 ms.
3. `GET_FEATURE` with report ID `0x00` and 64 bytes.

### Response frame

```
00 00 64 01 01 01 02 00 00 …
00 00 64 01 00 01 02 00 00 …
```

| Byte | Meaning |
|---|---|
| 0–1 | `00 00` in a valid frame (if they aren't zero, it's transient garbage after reconnecting and is discarded) |
| **2** | **Battery in %** (`0x64` = 100). `0` means the receiver hasn't received data from the mouse yet, **not** 0 % |
| 3 | Unknown; `01` in every capture |
| 4 | Unknown; toggles between `01` and `00`. It may be the link or charging state, **unconfirmed** |
| 5–6 | Unknown (`01 02`) |

Source: the `0xF7` query is documented by
[Aiacos/ajazz-control-center](https://github.com/Aiacos/ajazz-control-center) (`docs/protocols/mouse/aj_series_opcode_table.md`).
Cheddar reimplements it without using its code.

---

## AJAZZ Compx (VID `0x248A`, PID `0x5B2F` / `0x5B2E`) · 🧪 experimental

- 33-byte feature report `0x0C`.
- Request: `0C 01 20 00 <seq> 00 …`. The receiver **ignores a request with the same sequence number as the previous one**,
  so a random one is used.
- Response (`GET_FEATURE 0x0C`): `rx[2] == 0x20`, `rx[6]` is the length (0 = no data), `rx[0x12]` the battery in %
  and `rx[0x13]` the state (1 = charging, 2 = full, 0 = discharging).

Source: [aj159-battery-plasmoid](https://github.com/Rafael-Ibarra-Beltran/aj159-battery-plasmoid) (MIT), which in turn credits whiskerd.

## AJAZZ XCTECH (VID `0x249A`, PID `0x5C2F`) · 🧪 experimental

- Vendor interface (`MI_02` on Linux). 33-byte output report `00 10 00 …` ("device info" query).
- Response (input): `10 00 01 <len> <devId ×4 ASCII> … <battery at byte 13>`. For example, `devId = "M620"` for the AJ159 family.
- The receiver also sends `C0 <link> <pct>` frames on its own. They only count if `link != 0`, because `C0 00` is a command echo.

Source: [Ajazz-AJ159P-Linux](https://github.com/Khabarovsk6000/Ajazz-AJ159P-Linux) (MIT).

## Attack Shark, Xenta receiver (VID `0x1D57`, PID `0xFA60` / `0xFA62` / `0xFA65`) · 🧪 experimental

This is a **passive** protocol: nothing is sent. The collection with usage page `0x000A` emits every ~2 s:

```
03 MM 40 ST NN
```

| Byte | Meaning |
|---|---|
| `03` | Report ID |
| `MM` | Model (`55` X11, `4E` X3 Max, `E5` V3 Pro, `24` V6, `10` X6/R1, `02` X8 SE, `06` X8 Plus, `08` X8 Pro) |
| `40` | Battery frame (`41` on some variants) |
| `ST` | `01` on battery, `02` connected but not charging, `03` charging |
| `NN` | Battery in %. The X6/R1 reports it **in tens** (0–10) |

Right after reconnecting, a false `03 MM 40 01 64` (100 %) may arrive, so two identical consecutive frames are required.

On some receivers (for example the X8 Plus behind `1D57:FA60`) the `0x000A` collection is **not** the interface's primary
collection (that one is `0001:0080`); this is why drivers must check every usage pair (issue #1).

Sources: [Attack-Shark-Battery-KDE](https://gitlab.com/kxinha/Attack-Shark-Battery-KDE),
[attackshark-battery-windows](https://github.com/daeoxide/attackshark-battery-windows) (MIT) and
[BatteryTray](https://github.com/qu1ncky/BatteryTray) (MIT, model table).

## Logitech HID++ 2.0 (VID `0x046D`) · 🧪 experimental

- Vendor collection `0xFF00 / 0x0002` (20-byte long reports `0x11`):
  `11 <devIdx> <featIdx> <func<<4 | swId> <parameters ×16>`.
- `devIdx`: `0xFF` for a direct connection (wired or Bluetooth), `1–6` for devices paired to a receiver.
- `IRoot` (featIdx `0x00`), function 0 `getFeature(featureId)`: returns the feature index (0 = not supported).
- Battery features, in order of preference:
  - `0x1004` Unified Battery → function 1 `getStatus`: `[soc %, levels, charging state, …]`
  - `0x1000` Battery Level Status → function 0: `[level %, next level, state]`
  - `0x1001` Battery Voltage → function 0: `[mV high, mV low, flags]` (converted to % with an approximate LiPo curve)
- HID++ 1.0 devices: register `0x0D` (battery %) or `0x07` (battery level), read with a short report `0x10`.
- Errors: featIdx `0x8F` (HID++ 1.0, e.g. no device at that index) or `0xFF` (HID++ 2.0).

Reference: the public HID++ 2.0 specification and [Solaar](https://github.com/pwr-Solaar/Solaar) (facts only).

## Logitech G headsets (VID `0x046D`, HID++ `0x1F20`) · 🧪 experimental

Sources: [Sapd/HeadsetControl](https://github.com/Sapd/HeadsetControl) (GPL-3.0, facts only: PIDs and voltage curves) and [Solaar](https://github.com/pwr-Solaar/Solaar) (GPL-2.0, facts only: `0x1F20` reply flags).

- PIDs: G933 `0A5B`, G935 `0A87`, G733 `0AB5` / `0AFE` / `0B1F`, G533 `0A66`, G PRO `0AA7`, G PRO X `0AAA` / `0ABA`, G PRO X 2 `0AFB` / `0AFC`. For these PIDs only the dongle's `0xFF43 / 0x0202` collection is used (long reports `0x11`); mice and receivers keep `0xFF00 / 0x0002` (and `0xFF43 / 0x0302` on the PRO X3).
- Device index `0xFF` only: no reply means the headset is off (`1–6` aren't tried).
- `IRoot` `getFeature(0x1F20)` → feature index; then `0x1F20` ADC Measurement, function 0 → `[mV high, mV low, flags]`. Flags bit 0 = valid reading (clear: no reading), bit 1 = charging. A voltage outside 3000–4500 mV (`0`, `FFFF`) is no reading either.
- Millivolts → percent: linear interpolation on a curve for each model family, clamped to 0–100 %:

| Family | Curve (mV → %) |
|---|---|
| G933, G935, G733 | 4100 → 100, 3950 → 80, 3850 → 60, 3750 → 40, 3650 → 20, 3500 → 10, 3300 → 5, 3150 → 0 |
| G533 | 4200 → 100, 3850 → 50, 3790 → 30, 3750 → 20, 3680 → 5, 3330 → 0 |
| G PRO, PRO X, PRO X 2 | 4150 → 100, 3830 → 50, 3780 → 30, 3740 → 20, 3670 → 5, 3320 → 0 |

## Razer (VID `0x1532`) · 🧪 experimental

90-byte feature report with report ID 0:

```
status | transactionID | remaining(2) | protocolType | dataSize | class | command | args[80] | crc | 0
```

- Battery: class `0x07`, command `0x80` → `args[1]` (0–255) scaled to %.
- Charging: class `0x07`, command `0x84` → `args[1] == 1`.
- `crc` = XOR of bytes 2…87. Correct response: `status == 0x02` (`0x01` = busy).
- `transactionID`: `0x1F` on recent wireless mice and `0xFF`/`0x3F` on others. They are tried in that order.

Reference: format documented by [openrazer](https://github.com/openrazer/openrazer) (facts only).

## Bluetooth and native devices · ✅

macOS publishes the `BatteryPercent` property in the IORegistry for the Magic Mouse and other Bluetooth mice it recognizes.
Cheddar reads it with `IORegistryEntrySearchCFProperty` without talking to the device.

## SteelSeries (VID `0x1038`) · 🧪 experimental

Sources: [flozz/rivalcfg](https://github.com/flozz/rivalcfg) (WTFPL), [3F3Feng/trafficmonitor-mousemonitor](https://github.com/3F3Feng/trafficmonitor-mousemonitor) (MIT), [HaloBattery](https://github.com/HeyOkay/HaloBattery) (MIT).

- Vendor collection `0xFFC0`. 64-byte output report without ID; the response arrives as an input report.
- **Aerox 3/5/9 and Prime**: `92` wired, `D2` (= `92 | 0x40`) through the receiver. Response `<echo> <level>`: bit 7 = charging, bits 0–6 = step 1–21 → `(v − 1) × 5` %. If the value is greater than 21, it's already the percentage. `0` = mouse asleep. Confirmed example: `d2 04` = 15 %.
- **Rival 3 Wireless / Rival 650**: `AA 01`. Response `<level> ? <charging>` (rivalcfg) or `AA <level> ? <charging>` (steel-mouse).

## HyperX (VID `0x03F0`) · 🧪 experimental

- **Pulsefire Haste Wireless** (`028E` receiver, `048E` wired), from [okms/haste-control](https://github.com/okms/haste-control) (MIT, verified on macOS). Collection `0xFF00`/`0x01`, 64-byte output without ID `51 00…`. Response `51 00 00 09 <level> <charging> <threshold> … <mV LE>`. The response `51 … 02 EC AC` means "no data" (mouse asleep).
- **Pulsefire Haste 2 Wireless** (`0D97`, `0F98`), NGENUITY protocol documented by HaloBattery. Output with report ID `0x50`: `50 02 00…`. Response with ID `0x51`: `51 02 <level> <state> <temp i16> <mV u16>`. State: 0 not charging, 1 charging, 2 full, 3 error, `FF` unknown.

## HyperX headsets (VID `0x0951`, `0x03F0`) · ✅ Cloud Flight `0951:1723` verified, others 🧪 experimental

Sources: [LennardKittner/HyperHeadset](https://github.com/LennardKittner/HyperHeadset) (MIT, voltage table and all four protocols), [srn/hyperx-cloud-flight-wireless](https://github.com/srn/hyperx-cloud-flight-wireless) and [kondinskis/hyperx-cloud-flight](https://github.com/kondinskis/hyperx-cloud-flight) (MIT, Cloud Flight), and [Sapd/HeadsetControl](https://github.com/Sapd/HeadsetControl) (GPL-3.0, facts only).

Every request is a status query sent as an output report (report ID first, zero-padded), answered by an input report that echoes the request header. With the headset off there is no reply.

- **Cloud Flight Wireless** (`0951:1723` ✅, `0951:16C4` 🧪): request `21 FF 05` padded to 20 bytes, through collection `FF90:0303` (`FF53:0303` on `16C4`). Response `21 FF 05 <mV hi> <mV lo> …` (big-endian millivolts). Power (`64 01`/`64 03`), mute (`65 …`) and volume reports are ignored.
  - Millivolts → percent with HyperHeadset's table: each threshold reached adds 5 % (`3328 3584 3674 3704 3732 3744 3754 3764 3774 3784 3794 3804 3824 3840 3860 3890 3910 3940 3960 3970`), 5 % minimum. Verified example: `21 FF 05 0F 5D` = 3933 mV → 85 %.
  - The headset doesn't report charging; it's deduced from the voltage. Measured on `0951:1723`: unplugged, a steady 3929 mV; 5–10 s after plugging in the cable it climbs past 4116 mV (3981, 4115, 4238, 4391) and settles at 4406–4426 mV while charging; unplugged, it drops at once to ~3950 mV and then decays slowly.
  - From 4116 mV on the voltage is the charger's: the reading is *charging, level unknown* and Cheddar keeps the last level read before charging (or shows `--` if there's none).
  - Near full and unplugged it also sits at a steady 4013 mV, so a first sample in 3940–4115 mV gets a second one 0.5 s later: a rise of 20 mV or more is the charge ramp (charging, level unknown); otherwise the second sample is the reading.
  - The interface has several collections and the reply arrives through any of them: the driver claims only one, so the headset is listed once.
- **Cloud II Wireless** (`03F0:0696`, `03F0:018B`), collection `FF90:0303`, 20 bytes: `06 FF BB 02` → byte 7 = percent; `06 FF BB 03` → byte 4 = charging state.
- **Cloud Alpha Wireless** (`03F0:098D`), the interface's primary collection, 64 bytes: `21 BB 0B` → byte 3 = percent; `21 BB 0C` → byte 3 = charging state.
- **Cloud III S Wireless** (`03F0:02CC`), collection `01C0:0001`, 64 bytes: `0C 02 03 01 00 06` → byte 6 = percent (`FF` = headset off); `0C 02 03 01 00 48` → byte 6 = charging state.
- Charging state: `0` not charging, `1` charging, `2` full. A percent of `0` or `FF` is no reading.

## Glorious and LAMZU Maya X (Sinowealth) · 🧪 experimental

Sources: HaloBattery (MIT, confirmed on Model O, O- and Maya X), [Ryu-CZ/hid-glorious-battery](https://github.com/Ryu-CZ/hid-glorious-battery) and [korkje/mxw](https://github.com/korkje/mxw).

- 64-byte feature report 0 (collection `0xFFFF` or `0xFFA0`).
- `SET_FEATURE`: `00 00 02 02 00 83` + zeros. Wait ~100 ms.
- `GET_FEATURE`: `A1 00 02 02 00 83 <charging> <level>`. The first byte is the state: `A1` awake, `A2` waking up, `A4` asleep. Only `A1` with `83` is a valid reading.
- The report is a shared mailbox. If SignalRGB or another app writes to it, the response doesn't contain `83` and is discarded.

## Compx receivers: Pulsar, VXE / ATK, LAMZU Atlantis, VGN, Zaopin, Teevolution · 🧪 experimental

Sources: [sizzlins/vxe-mouse-battery](https://github.com/sizzlins/vxe-mouse-battery) (MIT, verified on the VXE R1 PRO) and HaloBattery (MIT, confirmed on several models), based on andrewrabert/python-pulsar-mouse-tool.

- Collection `0xFF02`/`0x0002`, report ID `0x08`, 16-byte packet for both output and input.
- Packet: `<cmd> <status> <addr lo> <addr hi> <len> <payload ×10> <checksum>`, with `checksum = 0x55 − (0x08 + sum(bytes 0…14))`.
- `GetBatteryLevel` = `0x04`. Request: `08 04 00…00 49`.
- Response: `08 04 00 00 00 02 <level> <charging> <mV hi> <mV lo> … <checksum>`. Example: `… 5F 01 10 3B` = 95 %, charging, 4155 mV. If the checksum doesn't match, the response is discarded.

## Ninjutso Sora V3 (VID `0x093A`) · 🧪 experimental

Source: HaloBattery (MIT), based on OpenMouse-Project/mouse-protocol.

- Collection `0xFF01`, feature report `0x06`.
- Battery: `06 12 00 00 01 00…`. Charging: `06 11 00 00 01 00…`.
- Response: `06 <cmd> 00 00 01 00 01 00 <value>`.

## Darmoshark, Nordic receiver (VID `0x1915`) · 🧪 experimental

Sources: [ayasaki-exs/darmoshark-battery](https://github.com/ayasaki-exs/darmoshark-battery) (GPL-2.0, only the description was used) and HaloBattery (MIT, confirmed on the N5).

- Collection `0xFF0A`/`0x0001`, 64-byte output and input without ID.
- Request: `41 00 81 01` through the receiver or `01 00 81 01` wired, followed by zeros. The checksum at byte 63 makes the sum of the whole report `0xA1`.
- Response: `(r[0] & 0x3F) == 1` and `r[3] == 1`. If `r[6..7] == 15 19`, the level is at `r[11]`; otherwise at `r[6]`. The charging byte hasn't been decoded yet.
