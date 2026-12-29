# Daikin 2

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `DAIKIN2`. The relevant implementation entry points are `IRsend::sendDaikin2`, `IRrecv::decodeDaikin2`.

The source identifies Daikin ARC477A1 remote, Daikin FTXZ25NV1B A/C, Daikin FTXZ35NV1B A/C, Daikin FTXZ50NV1B A/C.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendDaikin2` | 10024 µs | 25180 µs | 0 µs | 0 µs | 0 µs | 0 µs | 0 µs | 0 µs | 36700 Hz | 50% |
| `sendDaikin2` | 3500 µs | 1728 µs | 460 µs | 1270 µs | 460 µs | 420 µs | 460 µs | 35204 µs | 36700 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 312 bits.

- `sendDaikin2` sends 0 payload bits from `static_cast<uint64_t>(0)`, LSB first.
- `sendDaikin2` sends 20 payload bytes from `data`, LSB first within each byte, in buffer order.
- `sendDaikin2` sends `nbytes - kDaikin2Section1Length` payload bytes from `data + kDaikin2Section1Length`, LSB first within each byte, in buffer order.

In `Daikin2Protocol` byte 7, the source lists these low-to-high bit fields: `Light` 4–5, `Beep` 6–7.

In `Daikin2Protocol` byte 8, the source lists these low-to-high bit fields: `FreshAir` 0, `Mold` 3, `Clean` 5, `FreshAirHigh` 7.

In `Daikin2Protocol` byte 13, the source lists these low-to-high bit fields: `EyeAuto` 7.

In `Daikin2Protocol` byte 17, the source lists these low-to-high bit fields: `SwingH` 0–7.

In `Daikin2Protocol` byte 18, the source lists these low-to-high bit fields: `SwingV` 0–3.

In `Daikin2Protocol` byte 19, the source lists these low-to-high bit fields: `Sum1` 0–7.

In `Daikin2Protocol` byte 25, the source lists these low-to-high bit fields: `Power` 0, `OnTimer` 1, `OffTimer` 2, `Mode` 4–6.

In `Daikin2Protocol` byte 26, the source lists these low-to-high bit fields: `Temp` 1–6, `HumidOn` 7.

In `Daikin2Protocol` byte 27, the source lists these low-to-high bit fields: `Humidity` 0–7.

In `Daikin2Protocol` byte 28, the source lists these low-to-high bit fields: `Fan` 4–7.

In `Daikin2Protocol` byte 33, the source lists these low-to-high bit fields: `Powerful` 0, `Quiet` 5.

In `Daikin2Protocol` byte 36, the source lists these low-to-high bit fields: `Eye` 1, `Econo` 2, `Purify` 4, `SleepTimer` 5.

In `Daikin2Protocol` byte 38, the source lists these low-to-high bit fields: `Sum2` 0–7.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRDaikin2` | `setRaw`, `on`, `off`, `setPower`, `setMode`, `setTemp`, `setFan`, `setSwingVertical`, `setSwingHorizontal`, `setCurrentTime`, `setBeep`, `setLight`, `setMold`, `setClean`, `setFreshAir`, `setFreshAirHigh`, `setEyeAuto`, `setEye`, `setEcono`, `setQuiet`, `setPowerful`, `setPurify`, `setHumidity` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `Daikin2Protocol` | `CurrentTime` (12), `Power2` (1), `Light` (2), `Beep` (2), `FreshAir` (1), `Mold` (1), `Clean` (1), `FreshAirHigh` (1), `EyeAuto` (1), `SwingH` (8), `SwingV` (4), `Sum1` (8), `Power` (1), `OnTimer` (1), `OffTimer` (1), `Mode` (3), `Temp` (6), `HumidOn` (1), `Humidity` (8), `Fan` (4), `OnTime` (12), `OffTime` (12), `Powerful` (1), `Quiet` (1), `Eye` (1), `Econo` (1), `Purify` (1), `SleepTimer` (1), `Sum2` (8) |

| Native state constant | Value |
| --- | --- |
| `kDaikin2SwingVHighest` | 1 |
| `kDaikin2SwingVHigh` | 2 |
| `kDaikin2SwingVUpperMiddle` | 3 |
| `kDaikin2SwingVLowerMiddle` | 4 |
| `kDaikin2SwingVLow` | 5 |
| `kDaikin2SwingVLowest` | 6 |
| `kDaikin2SwingVBreeze` | 12 |
| `kDaikin2SwingVCirculate` | 13 |
| `kDaikin2SwingVOff` | 14 |
| `kDaikin2SwingVAuto` | 15 |
| `kDaikin2SwingVSwing` | 15 |
| `kDaikin2SwingHWide` | 163 |
| `kDaikin2SwingHLeftMax` | 168 |
| `kDaikin2SwingHLeft` | 169 |
| `kDaikin2SwingHMiddle` | 170 |
| `kDaikin2SwingHRight` | 171 |
| `kDaikin2SwingHRightMax` | 172 |
| `kDaikin2SwingHAuto` | 190 |
| `kDaikin2SwingHOff` | 191 |
| `kDaikin2SwingHSwing` | 190 |
| `kDaikin2HumidityHeatLow` | 40 |
| `kDaikin2HumidityHeatMedium` | 45 |
| `kDaikin2HumidityHeatHigh` | 50 |
| `kDaikin2HumidityDryLow` | 50 |
| `kDaikin2HumidityDryMedium` | 55 |
| `kDaikin2HumidityDryHigh` | 60 |
| `kDaikin2HumidityAuto` | 255 |
| `kDaikin2MinCoolTemp` | 18 |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendDaikin2`.

- `sendDaikin2` passes 0 extra repeat(s) to the generic sender for this burst group.

State integrity is implemented by these helpers:

- `IRDaikin2::validChecksum` uses `sumBytes`
- `IRDaikin2::checksum` uses `sumBytes` writes `_.Sum1 = sumBytes(_.raw, kDaikin2Section1Length - 1)`, `_.Sum2 = sumBytes(_.raw + kDaikin2Section1Length, kDaikin2Section2Length - 1)`

## References

- [ir_Daikin.cpp](../references/IRremoteESP8266/src/ir_Daikin.cpp) (sendDaikin2, decodeDaikin2)
- [ir_Daikin.h](../references/IRremoteESP8266/src/ir_Daikin.h) (state fields, constants, and supported models)
- [ir_Daikin_test.cpp](../references/IRremoteESP8266/test/ir_Daikin_test.cpp) (waveform and state test cases)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
