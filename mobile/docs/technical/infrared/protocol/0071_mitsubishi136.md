# Mitsubishi 136

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `MITSUBISHI136`. The relevant implementation entry points are `IRsend::sendMitsubishi136`, `IRrecv::decodeMitsubishi136`.

The source identifies Mitsubishi Electric PEAD-RP71JAA Ducted A/C, Mitsubishi Electric 001CP T7WE10714 remote, Mitsubishi Electric PAR-FA32MA remote.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendMitsubishi136` | 3324 µs | 1474 µs | 467 µs | 1137 µs | 467 µs | 351 µs | 467 µs | 100000 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 136 bits.

- `sendMitsubishi136` sends `nbytes` payload bytes from `data`, LSB first within each byte, in buffer order.

In `Mitsubishi136Protocol` byte 5, the source lists these low-to-high bit fields: `Power` 6.

In `Mitsubishi136Protocol` byte 6, the source lists these low-to-high bit fields: `Mode` 0–2, `Temp` 4–7.

In `Mitsubishi136Protocol` byte 7, the source lists these low-to-high bit fields: `Fan` 1–2, `SwingV` 4–7.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRMitsubishi136` | `setRaw`, `on`, `off`, `setPower`, `setTemp`, `setFan`, `setMode`, `setSwingV`, `setQuiet` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `Mitsubishi136Protocol` | `Power` (1), `Mode` (3), `Temp` (4), `Fan` (2), `SwingV` (4) |

| Native state constant | Value |
| --- | --- |
| `kMitsubishi136PowerByte` | 5 |
| `kMitsubishi136MinTemp` | 17 |
| `kMitsubishi136MaxTemp` | 30 |
| `kMitsubishi136Fan` | 0 |
| `kMitsubishi136Cool` | 1 |
| `kMitsubishi136Heat` | 2 |
| `kMitsubishi136Auto` | 3 |
| `kMitsubishi136Dry` | 5 |
| `kMitsubishi136SwingVLowest` | 0 |
| `kMitsubishi136SwingVLow` | 1 |
| `kMitsubishi136SwingVHigh` | 2 |
| `kMitsubishi136SwingVHighest` | 3 |
| `kMitsubishi136SwingVAuto` | 12 |
| `kMitsubishi136FanMin` | 0 |
| `kMitsubishi136FanLow` | 1 |
| `kMitsubishi136FanMed` | 2 |
| `kMitsubishi136FanMax` | 3 |
| `kMitsubishi136FanQuiet` | 0 |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendMitsubishi136`.

- `sendMitsubishi136` passes `repeat` extra repeat(s) to the generic sender for this burst group.

State integrity is implemented by these helpers:

- `IRMitsubishi136::checksum` writes `_.raw[kMitsubishi136PowerByte + 6 + i] = ~_.raw[kMitsubishi136PowerByte + i]`
- `IRMitsubishi136::validChecksum`

## References

- [ir_Mitsubishi.cpp](../references/IRremoteESP8266/src/ir_Mitsubishi.cpp) (sendMitsubishi136, decodeMitsubishi136)
- [ir_Mitsubishi.h](../references/IRremoteESP8266/src/ir_Mitsubishi.h) (state fields, constants, and supported models)
- [ir_Mitsubishi_test.cpp](../references/IRremoteESP8266/test/ir_Mitsubishi_test.cpp) (waveform and state test cases)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
