# Hitachi A/C

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `HITACHI_AC`. The relevant implementation entry points are `IRsend::sendHitachiAC`, `IRrecv::decodeHitachiAC`.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendHitachiAC` | 3300 µs | 1700 µs | 400 µs | 1250 µs | 400 µs | 500 µs | 400 µs | 100000 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 224 bits.

- `sendHitachiAC` sends `nbytes` payload bytes from `data`, `MSBfirst` within each byte, in buffer order.

In `HitachiProtocol` byte 10, the source lists these low-to-high bit fields: `Mode` 0–7.

In `HitachiProtocol` byte 11, the source lists these low-to-high bit fields: `Temp` 0–7.

In `HitachiProtocol` byte 13, the source lists these low-to-high bit fields: `Fan` 0–7.

In `HitachiProtocol` byte 14, the source lists these low-to-high bit fields: `SwingV` 7.

In `HitachiProtocol` byte 15, the source lists these low-to-high bit fields: `SwingH` 7.

In `HitachiProtocol` byte 17, the source lists these low-to-high bit fields: `Power` 0.

In `HitachiProtocol` byte 27, the source lists these low-to-high bit fields: `Sum` 0–7.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRHitachiAc` | `setRaw`, `setPower`, `on`, `off`, `setMode`, `setTemp`, `setFan`, `setSwingVertical`, `setSwingHorizontal` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `HitachiProtocol` | `Mode` (8), `Temp` (8), `Fan` (8), `SwingV` (1), `SwingH` (1), `Power` (1), `Sum` (8) |

| Native state constant | Value |
| --- | --- |
| `kHitachiAcAuto` | 2 |
| `kHitachiAcHeat` | 3 |
| `kHitachiAcCool` | 4 |
| `kHitachiAcDry` | 5 |
| `kHitachiAcFan` | 12 |
| `kHitachiAcFanAuto` | 1 |
| `kHitachiAcFanLow` | 2 |
| `kHitachiAcFanMed` | 3 |
| `kHitachiAcFanHigh` | 5 |
| `kHitachiAcMinTemp` | 16 |
| `kHitachiAcMaxTemp` | 32 |
| `kHitachiAcAutoTemp` | 23 |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendHitachiAC`.

- `sendHitachiAC` passes `repeat` extra repeat(s) to the generic sender for this burst group.

State integrity is implemented by these helpers:

- `IRHitachiAc::calcChecksum` uses `reverseBits` with result `reverseBits(sum, 8)`
- `IRHitachiAc::checksum` uses `calcChecksum` writes `_.Sum = calcChecksum(_.raw, length)`
- `IRHitachiAc::validChecksum` uses `calcChecksum` with result `(state[length - 1] == calcChecksum(state, length))`

## References

- [ir_Hitachi.cpp](../references/IRremoteESP8266/src/ir_Hitachi.cpp) (sendHitachiAC, decodeHitachiAC)
- [ir_Hitachi.h](../references/IRremoteESP8266/src/ir_Hitachi.h) (state fields, constants, and supported models)
- [ir_Hitachi_test.cpp](../references/IRremoteESP8266/test/ir_Hitachi_test.cpp) (waveform and state test cases)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
