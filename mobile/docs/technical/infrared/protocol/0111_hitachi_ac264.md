# Hitachi A/C 264

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `HITACHI_AC264`. The relevant implementation entry points are `IRsend::sendHitachiAc264`.

The source identifies Hitachi RAR-2P2 remote, Hitachi RAK-25NH5 A/C.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendHitachiAC` | 3300 µs | 1700 µs | 400 µs | 1250 µs | 400 µs | 500 µs | 400 µs | 100000 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 264 bits.

- `sendHitachiAC` sends `nbytes` payload bytes from `data`, `MSBfirst` within each byte, in buffer order.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRHitachiAc264` | `setRaw`, `setFan` |

## Device State

| Native state constant | Value |
| --- | --- |
| `kHitachiAc264ButtonPowerMode` | 19 |
| `kHitachiAc264ButtonFan` | 66 |
| `kHitachiAc264ButtonTempDown` | 67 |
| `kHitachiAc264ButtonTempUp` | 68 |
| `kHitachiAc264ButtonSwingV` | 129 |
| `kHitachiAc264MinTemp` | 16 |
| `kHitachiAc264MaxTemp` | 32 |
| `kHitachiAc264Fan` | 1 |
| `kHitachiAc264Cool` | 3 |
| `kHitachiAc264Dry` | 5 |
| `kHitachiAc264Heat` | 6 |
| `kHitachiAc264FanMin` | 1 |
| `kHitachiAc264FanLow` | 1 |
| `kHitachiAc264FanMedium` | 3 |
| `kHitachiAc264FanHigh` | 4 |
| `kHitachiAc264FanAuto` | 5 |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendHitachiAc264`.

The wrapper calls `IRsend::sendHitachiAC` for nested encoding or transmission.

- `sendHitachiAC` passes `repeat` extra repeat(s) to the generic sender for this burst group.

Integrity field details are unverified unless identified in the frame layout or cited sender.

## References

- [ir_Hitachi.cpp](../references/IRremoteESP8266/src/ir_Hitachi.cpp) (sendHitachiAc264, sendHitachiAC)
- [ir_Hitachi.h](../references/IRremoteESP8266/src/ir_Hitachi.h) (state fields, constants, and supported models)
- [ir_Hitachi_test.cpp](../references/IRremoteESP8266/test/ir_Hitachi_test.cpp) (waveform and state test cases)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
