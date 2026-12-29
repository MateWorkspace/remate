# GI Cable

## Overview

**Statefulness:** Stateless.

The bundled IRremoteESP8266 library identifies this format as `GICABLE`. The relevant implementation entry points are `IRsend::sendGICable`, `IRrecv::decodeGICable`.

The source identifies G.I. Cable XRC-200 remote.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendGICable` | 9000 µs | 4400 µs | 550 µs | 4400 µs | 550 µs | 2200 µs | 550 µs | 6450 µs | 39000 Hz | 50% |
| `sendGICable` | 9000 µs | 2200 µs | 0 µs | 0 µs | 0 µs | 0 µs | 550 µs | 6450 µs | 39000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 16 bits.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| command | `0` |
| address | `0` |

- `sendGICable` sends `nbits` payload bits from `data`, MSB first.
- `sendGICable` sends 0 payload bits from `0`, MSB first.

## Commands and Buttons

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeGICable, SyntheticDecode` | value `0x8807`, address `0x0`, command `0x0` |
| `TestDecodeGICable, RealExampleDecodeOK` | value `0x8807`, address `0x0`, command `0x0` |
| `TestDecodeGICable, RealExampleDecodeLEFT` | value `0x6C0E`, address `0x0`, command `0x0` |
| `TestDecodeGICable, RealExampleDecodeZEROKey` | value `0x0`, address `0x0`, command `0x0` |

## Device State

Unknown. The source exposes the captured or transmitted word; a separate device state model is unverified.

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendGICable`.

The generic dispatch enforces at least 1 additional repeat(s) for the integer-payload path when applicable. Individual senders can apply their own sequence.

- `sendGICable` passes 0 extra repeat(s) to the generic sender for this burst group. The group also has a minimum total duration of 99600 µs.
- `sendGICable` passes `repeat - 1` extra repeat(s) to the generic sender for this burst group. The group also has a minimum total duration of 99600 µs.

Integrity field details are unverified unless identified in the frame layout or cited sender.

For test vectors and waveform expectations, see the test cases cited below.

## References

- [ir_GICable.cpp](../references/IRremoteESP8266/src/ir_GICable.cpp) (sendGICable, decodeGICable)
- [ir_GICable_test.cpp](../references/IRremoteESP8266/test/ir_GICable_test.cpp) (TestDecodeGICable, SyntheticDecode, TestDecodeGICable, RealExampleDecodeOK, TestDecodeGICable, RealExampleDecodeLEFT, TestDecodeGICable, RealExampleDecodeZEROKey)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
