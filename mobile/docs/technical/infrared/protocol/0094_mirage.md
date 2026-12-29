# Mirage

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `MIRAGE`. The relevant implementation entry points are `IRsend::sendMirage`, `IRrecv::decodeMirage`.

The source identifies Mirage VLU series A/C, Maxell MX-CH18CF A/C, Maxell KKG9A-C1 remote, Tronitechnik Reykir 9000 A/C, Tronitechnik KKG29A-C1 remote.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendMirage` | 8360 µs | 4248 µs | 554 µs | 1592 µs | 554 µs | 545 µs | 554 µs | 100000 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 120 bits.

- `sendMirage` sends `nbytes` payload bytes from `data`, LSB first within each byte, in buffer order.

In `Mirage120Protocol` byte 0, the source lists these low-to-high bit fields: `Header` 0–7.

In `Mirage120Protocol` byte 1, the source lists these low-to-high bit fields: `Temp` 0–7.

In `Mirage120Protocol` byte 4, the source lists these low-to-high bit fields: `Fan` 0–1, `Mode` 4–7.

In `Mirage120Protocol` byte 14, the source lists these low-to-high bit fields: `Sum` 0–7.

In `Mirage120Protocol` byte 3, the source lists these low-to-high bit fields: `Light_Kkg9ac1` 3.

In `Mirage120Protocol` byte 5, the source lists these low-to-high bit fields: `SwingAndPower` 1–7.

In `Mirage120Protocol` byte 6, the source lists these low-to-high bit fields: `Sleep_Kkg9ac1` 7.

In `Mirage120Protocol` byte 7, the source lists these low-to-high bit fields: `Turbo_Kkg9ac1` 3.

In `Mirage120Protocol` byte 11, the source lists these low-to-high bit fields: `Seconds` 0–7.

In `Mirage120Protocol` byte 12, the source lists these low-to-high bit fields: `Minutes` 0–7.

In `Mirage120Protocol` byte 13, the source lists these low-to-high bit fields: `Hours` 0–7.

In `Mirage120Protocol` byte 3, the source lists these low-to-high bit fields: `Quiet` 0.

In `Mirage120Protocol` byte 4, the source lists these low-to-high bit fields: `OffTimerEnable` 2, `OnTimerEnable` 3.

In `Mirage120Protocol` byte 5, the source lists these low-to-high bit fields: `SwingH` 0, `SwingV` 1, `LightToggle_Kkg29ac1` 2, `Power` 6–7.

In `Mirage120Protocol` byte 6, the source lists these low-to-high bit fields: `Filter` 1, `Sleep_Kkg29ac1` 3, `RecycleHeat` 6.

In `Mirage120Protocol` byte 7, the source lists these low-to-high bit fields: `SensorTemp` 0–5, `CleanToggle` 6, `IFeel` 7.

In `Mirage120Protocol` byte 8, the source lists these low-to-high bit fields: `OnTimerHours` 0–4, `Turbo_Kkg29ac1` 7.

In `Mirage120Protocol` byte 9, the source lists these low-to-high bit fields: `OnTimerMins` 0–5.

In `Mirage120Protocol` byte 10, the source lists these low-to-high bit fields: `OffTimerHours` 0–4.

In `Mirage120Protocol` byte 11, the source lists these low-to-high bit fields: `OffTimerMins` 0–5.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRMirageAc` | `setRaw`, `setModel`, `on`, `off`, `setPower`, `setMode`, `setTemp`, `setFan`, `setTurbo`, `setSleep`, `setLight`, `setClock`, `setSwingV`, `setSwingH`, `setQuiet`, `setCleanToggle`, `setFilter`, `setIFeel`, `setSensorTemp`, `setOnTimer`, `setOffTimer` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `Mirage120Protocol` | `Header` (8), `Temp` (8), `Fan` (2), `Mode` (4), `Sum` (8), `Light_Kkg9ac1` (1), `SwingAndPower` (7), `Sleep_Kkg9ac1` (1), `Turbo_Kkg9ac1` (1), `Seconds` (8), `Minutes` (8), `Hours` (8), `Quiet` (1), `OffTimerEnable` (1), `OnTimerEnable` (1), `SwingH` (1), `SwingV` (1), `LightToggle_Kkg29ac1` (1), `Power` (2), `Filter` (1), `Sleep_Kkg29ac1` (1), `RecycleHeat` (1), `SensorTemp` (6), `CleanToggle` (1), `IFeel` (1), `OnTimerHours` (5), `Turbo_Kkg29ac1` (1), `OnTimerMins` (6), `OffTimerHours` (5), `OffTimerMins` (6) |

| Native state constant | Value |
| --- | --- |
| `kMirageAcHeat` | 1 |
| `kMirageAcCool` | 2 |
| `kMirageAcDry` | 3 |
| `kMirageAcFan` | 5 |
| `kMirageAcFanAuto` | 0 |
| `kMirageAcFanHigh` | 1 |
| `kMirageAcFanMed` | 2 |
| `kMirageAcFanLow` | 3 |
| `kMirageAcKKG29AC1FanAuto` | 0 |
| `kMirageAcKKG29AC1FanHigh` | 1 |
| `kMirageAcKKG29AC1FanLow` | 2 |
| `kMirageAcKKG29AC1FanMed` | 3 |
| `kMirageAcMinTemp` | 16 |
| `kMirageAcMaxTemp` | 32 |
| `kMirageAcTempOffset` | 92 |
| `kMirageAcSensorTempOffset` | 20 |
| `kMirageAcSensorTempMax` | 43 |
| `kMirageAcPowerOff` | 95 |
| `kMirageAcSwingVOff` | 0 |
| `kMirageAcSwingVLowest` | 3 |
| `kMirageAcSwingVLow` | 5 |
| `kMirageAcSwingVMiddle` | 7 |
| `kMirageAcSwingVHigh` | 9 |
| `kMirageAcSwingVHighest` | 11 |
| `kMirageAcSwingVAuto` | 13 |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendMirage`.

- `sendMirage` passes `repeat` extra repeat(s) to the generic sender for this burst group.

State integrity is implemented by these helpers:

- `IRMirageAc::checksum` uses `calculateChecksum` writes `_.Sum = calculateChecksum(_.raw)`
- `IRMirageAc::validChecksum` uses `calculateChecksum` with result `calculateChecksum(data) == data[kMirageStateLength - 1]`
- `IRMirageAc::calculateChecksum` uses `sumNibbles` with result `sumNibbles(data, kMirageStateLength - 1)`

## References

- [ir_Mirage.cpp](../references/IRremoteESP8266/src/ir_Mirage.cpp) (sendMirage, decodeMirage)
- [ir_Mirage.h](../references/IRremoteESP8266/src/ir_Mirage.h) (state fields, constants, and supported models)
- [ir_Mirage_test.cpp](../references/IRremoteESP8266/test/ir_Mirage_test.cpp) (waveform and state test cases)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
