# Sherwood

## Overview

**Statefulness:** Stateless.

The bundled IRremoteESP8266 library identifies this format as `SHERWOOD`. The relevant implementation entry points are `IRsend::sendSherwood`.

The source identifies Sherwood RC-138 remote and RD6505(B) receiver.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendNEC` | 8960 µs | 4480 µs | 560 µs | 1680 µs | 560 µs | 560 µs | 560 µs | 22400 µs | 38000 Hz | 33% |
| `sendNEC` | 8960 µs | 2240 µs | 0 µs | 0 µs | 0 µs | 0 µs | 560 µs | 22400 µs | 38000 Hz | 33% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 32 bits.

- `sendNEC` sends `nbits` payload bits from `data`, MSB first.
- `sendNEC` sends 0 payload bits from `0`, MSB first.

## Commands and Buttons

Unknown. The transmitter accepts a payload; the source does not identify a verified button table in this entry.

## Device State

Unknown. The source exposes the captured or transmitted word; a separate device state model is unverified.

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendSherwood`.

The wrapper calls `IRsend::sendNEC` for nested encoding or transmission.

The generic dispatch enforces at least 1 additional repeat(s) for the integer-payload path when applicable. Individual senders can apply their own sequence.

- `sendNEC` passes 0 extra repeat(s) to the generic sender for this burst group. The group also has a minimum total duration of 108080 µs.
- `sendNEC` passes `repeat - 1` extra repeat(s) to the generic sender for this burst group. The group also has a minimum total duration of 108080 µs.

Integrity field details are unverified unless identified in the frame layout or cited sender.

## References

- [ir_Sherwood.cpp](../references/IRremoteESP8266/src/ir_Sherwood.cpp) (sendSherwood)
- [ir_NEC.cpp](../references/IRremoteESP8266/src/ir_NEC.cpp) (sendNEC)
- [ir_NEC.h](../references/IRremoteESP8266/src/ir_NEC.h) (state fields, constants, and supported models)
- [ir_Sherwood_test.cpp](../references/IRremoteESP8266/test/ir_Sherwood_test.cpp) (waveform and state test cases)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
