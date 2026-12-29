# Rhoss

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `RHOSS`. The relevant implementation entry points are `IRsend::sendRhoss`, `IRrecv::decodeRhoss`.

The source identifies Rhoss Idrowall MPCV 20-30-35-40.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendRhoss` | 3042 µs | 4248 µs | 648 µs | 1545 µs | 648 µs | 457 µs | 648 µs | 457 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

- `sendRhoss` also emits protocol-specific pulses outside the generic burst calls: mark 648 µs, space 100000 µs. Check the sender for loop and branch placement.

## Frame Layout

The library dispatcher reports a default message width of 96 bits.

- `sendRhoss` sends `nbytes` payload bytes from `data`, LSB first within each byte, in buffer order.

In `RhossProtocol` byte 1, the source lists these low-to-high bit fields: `Temp` 0–3.

In `RhossProtocol` byte 4, the source lists these low-to-high bit fields: `Fan` 0–1, `Mode` 4–7.

In `RhossProtocol` byte 5, the source lists these low-to-high bit fields: `Swing` 0, `Power` 6–7.

In `RhossProtocol` byte 11, the source lists these low-to-high bit fields: `Sum` 0–7.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRRhossAc` | `setRaw`, `on`, `off`, `setPower`, `setTemp`, `setFan`, `setSwing`, `setMode` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `RhossProtocol` | `Temp` (4), `Fan` (2), `Mode` (4), `Swing` (1), `Power` (2), `Sum` (8) |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendRhoss`.

- `sendRhoss` passes 0 extra repeat(s) to the generic sender for this burst group.

State integrity is implemented by these helpers:

- `IRRhossAc::calcChecksum` uses `sumBytes` with result `sumBytes(state, length - 1)`
- `IRRhossAc::validChecksum` uses `calcChecksum` with result `(state[length - 1] == IRRhossAc::calcChecksum(state, length))`
- `IRRhossAc::checksum` uses `calcChecksum` writes `_.Sum = IRRhossAc::calcChecksum(_.raw, kRhossStateLength)`, `_.raw[kRhossStateLength - 1] = _.Sum`

## References

- [ir_Rhoss.cpp](../references/IRremoteESP8266/src/ir_Rhoss.cpp) (sendRhoss, decodeRhoss)
- [ir_Rhoss.h](../references/IRremoteESP8266/src/ir_Rhoss.h) (state fields, constants, and supported models)
- [ir_Rhoss_test.cpp](../references/IRremoteESP8266/test/ir_Rhoss_test.cpp) (waveform and state test cases)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
