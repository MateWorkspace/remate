# Hitachi A/C 344

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `HITACHI_AC344`. The relevant implementation entry points are `IRsend::sendHitachiAc344`.

The source identifies Hitachi RAS-22NK A/C, Hitachi RF11T1 remote.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendHitachiAC` | 3300 µs | 1700 µs | 400 µs | 1250 µs | 400 µs | 500 µs | 400 µs | 100000 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 344 bits.

- `sendHitachiAC` sends `nbytes` payload bytes from `data`, `MSBfirst` within each byte, in buffer order.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRHitachiAc344` | `setRaw`, `setSwingV`, `setSwingH` |

## Device State

| Native state constant | Value |
| --- | --- |
| `kHitachiAc344ButtonPowerMode` | 19 |
| `kHitachiAc344ButtonFan` | 66 |
| `kHitachiAc344ButtonTempDown` | 67 |
| `kHitachiAc344ButtonTempUp` | 68 |
| `kHitachiAc344ButtonSwingV` | 129 |
| `kHitachiAc344ButtonSwingH` | 140 |
| `kHitachiAc344MinTemp` | 16 |
| `kHitachiAc344MaxTemp` | 32 |
| `kHitachiAc344Fan` | 1 |
| `kHitachiAc344Cool` | 3 |
| `kHitachiAc344Dry` | 5 |
| `kHitachiAc344Heat` | 6 |
| `kHitachiAc344FanMin` | 1 |
| `kHitachiAc344FanLow` | 2 |
| `kHitachiAc344FanMedium` | 3 |
| `kHitachiAc344FanHigh` | 4 |
| `kHitachiAc344FanAuto` | 5 |
| `kHitachiAc344FanMax` | 6 |
| `kHitachiAc344SwingHAuto` | 0 |
| `kHitachiAc344SwingHRightMax` | 1 |
| `kHitachiAc344SwingHRight` | 2 |
| `kHitachiAc344SwingHMiddle` | 3 |
| `kHitachiAc344SwingHLeft` | 4 |
| `kHitachiAc344SwingHLeftMax` | 5 |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendHitachiAc344`.

The wrapper calls `IRsend::sendHitachiAC` for nested encoding or transmission.

- `sendHitachiAC` passes `repeat` extra repeat(s) to the generic sender for this burst group.

Integrity field details are unverified unless identified in the frame layout or cited sender.

## References

- [ir_Hitachi.cpp](../references/IRremoteESP8266/src/ir_Hitachi.cpp) (sendHitachiAc344, sendHitachiAC)
- [ir_Hitachi.h](../references/IRremoteESP8266/src/ir_Hitachi.h) (state fields, constants, and supported models)
- [ir_Hitachi_test.cpp](../references/IRremoteESP8266/test/ir_Hitachi_test.cpp) (waveform and state test cases)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
