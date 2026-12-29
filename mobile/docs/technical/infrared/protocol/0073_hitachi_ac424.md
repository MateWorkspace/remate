# Hitachi A/C 424

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `HITACHI_AC424`. The relevant implementation entry points are `IRsend::sendHitachiAc424`, `IRrecv::decodeHitachiAc424`.

The source identifies Hitachi RAR-8P2 remote, Hitachi RAS-AJ25H A/C.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendHitachiAc424` | 3416 µs | 1604 µs | 463 µs | 1208 µs | 463 µs | 372 µs | 463 µs | 100000 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

- `sendHitachiAc424` enables a carrier of 38000 Hz at 50% duty.
- `sendHitachiAc424` also emits protocol-specific pulses outside the generic burst calls: mark 29784 µs, space 49290 µs. Check the sender for loop and branch placement.

## Frame Layout

The library dispatcher reports a default message width of 424 bits.

- `sendHitachiAc424` sends `nbytes` payload bytes from `data`, LSB first within each byte, in buffer order.

In `Hitachi424Protocol` byte 11, the source lists these low-to-high bit fields: `Button` 0–7.

In `Hitachi424Protocol` byte 13, the source lists these low-to-high bit fields: `Temp` 2–7.

In `Hitachi424Protocol` byte 25, the source lists these low-to-high bit fields: `Mode` 0–3, `Fan` 4–7.

In `Hitachi424Protocol` byte 27, the source lists these low-to-high bit fields: `Power` 4.

In `Hitachi424Protocol` byte 35, the source lists these low-to-high bit fields: `SwingH` 0–2.

In `Hitachi424Protocol` byte 37, the source lists these low-to-high bit fields: `SwingV` 5.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRHitachiAc424` | `setInvertedStates`, `setRaw`, `setPower`, `on`, `off`, `setMode`, `setTemp`, `setFan`, `setButton`, `setSwingVToggle` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `Hitachi424Protocol` | `Button` (8), `Temp` (6), `Mode` (4), `Fan` (4), `Power` (1), `SwingH` (3), `SwingV` (1) |

| Native state constant | Value |
| --- | --- |
| `kHitachiAc424ButtonPowerMode` | 19 |
| `kHitachiAc424ButtonFan` | 66 |
| `kHitachiAc424ButtonTempDown` | 67 |
| `kHitachiAc424ButtonTempUp` | 68 |
| `kHitachiAc424ButtonSwingV` | 129 |
| `kHitachiAc424ButtonSwingH` | 140 |
| `kHitachiAc424MinTemp` | 16 |
| `kHitachiAc424MaxTemp` | 32 |
| `kHitachiAc424FanTemp` | 27 |
| `kHitachiAc424Fan` | 1 |
| `kHitachiAc424Cool` | 3 |
| `kHitachiAc424Dry` | 5 |
| `kHitachiAc424Heat` | 6 |
| `kHitachiAc424FanMin` | 1 |
| `kHitachiAc424FanLow` | 2 |
| `kHitachiAc424FanMedium` | 3 |
| `kHitachiAc424FanHigh` | 4 |
| `kHitachiAc424FanAuto` | 5 |
| `kHitachiAc424FanMax` | 6 |
| `kHitachiAc424FanMaxDry` | 2 |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendHitachiAc424`.

- `sendHitachiAc424` passes 0 extra repeat(s) to the generic sender for this burst group.

Integrity field details are unverified unless identified in the frame layout or cited sender.

## References

- [ir_Hitachi.cpp](../references/IRremoteESP8266/src/ir_Hitachi.cpp) (sendHitachiAc424, decodeHitachiAc424)
- [ir_Hitachi.h](../references/IRremoteESP8266/src/ir_Hitachi.h) (state fields, constants, and supported models)
- [ir_Hitachi_test.cpp](../references/IRremoteESP8266/test/ir_Hitachi_test.cpp) (waveform and state test cases)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
