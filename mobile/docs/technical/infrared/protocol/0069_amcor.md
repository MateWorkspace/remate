# Amcor

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `AMCOR`. The relevant implementation entry points are `IRsend::sendAmcor`, `IRrecv::decodeAmcor`.

The source identifies Amcor ADR-853H A/C, Amcor TAC-495 remote, Amcor TAC-444 remote.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendAmcor` | 8200 µs | 4200 µs | 1500 µs | 600 µs | 600 µs | 1500 µs | 1900 µs | 34300 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 64 bits.

- `sendAmcor` sends `nbytes` payload bytes from `data`, LSB first within each byte, in buffer order.

In `AmcorProtocol` byte 1, the source lists these low-to-high bit fields: `Mode` 0–2, `Fan` 4–6.

In `AmcorProtocol` byte 2, the source lists these low-to-high bit fields: `Temp` 1–6.

In `AmcorProtocol` byte 5, the source lists these low-to-high bit fields: `Power` 4–7.

In `AmcorProtocol` byte 6, the source lists these low-to-high bit fields: `Max` 0–1, `Vent` 6–7.

In `AmcorProtocol` byte 7, the source lists these low-to-high bit fields: `Sum` 0–7.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRAmcorAc` | `setRaw`, `on`, `off`, `setPower`, `setTemp`, `setMax`, `setFan`, `setMode` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `AmcorProtocol` | `Mode` (3), `Fan` (3), `Temp` (6), `Power` (4), `Max` (2), `Vent` (2), `Sum` (8) |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendAmcor`.

The generic dispatch enforces at least 1 additional repeat(s) for the integer-payload path when applicable. Individual senders can apply their own sequence.

- `sendAmcor` passes `repeat` extra repeat(s) to the generic sender for this burst group.

State integrity is implemented by these helpers:

- `IRAmcorAc::calcChecksum` uses `sumNibbles` with result `irutils::sumNibbles(state, length - 1)`
- `IRAmcorAc::validChecksum` uses `calcChecksum` with result `(state[length - 1] == IRAmcorAc::calcChecksum(state, length))`
- `IRAmcorAc::checksum` uses `calcChecksum` writes `_.Sum = IRAmcorAc::calcChecksum(_.raw, kAmcorStateLength)`

## References

- [ir_Amcor.cpp](../references/IRremoteESP8266/src/ir_Amcor.cpp) (sendAmcor, decodeAmcor)
- [ir_Amcor.h](../references/IRremoteESP8266/src/ir_Amcor.h) (state fields, constants, and supported models)
- [ir_Amcor_test.cpp](../references/IRremoteESP8266/test/ir_Amcor_test.cpp) (waveform and state test cases)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
