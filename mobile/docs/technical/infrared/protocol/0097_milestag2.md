# MilesTag 2

## Overview

**Statefulness:** Stateless.

The bundled IRremoteESP8266 library identifies this format as `MILESTAG2`. The relevant implementation entry points are `IRsend::sendMilestag2`, `IRrecv::decodeMilestag2`.

The source identifies Milestag2 Various.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendMilestag2` | 2400 µs | 600 µs | 1200 µs | 600 µs | 600 µs | 600 µs | 0 µs | 32000 µs | 38000 Hz | 25% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 14 bits.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| command | `data & 0x3F` |
| address | `data >> 6` |
| command | `(data >> 8) & 0xFF` |
| address | `(data >> 16) & 0x7F` |
| command | `0` |
| address | `0` |

- `sendMilestag2` sends `nbits` payload bits from `data`, MSB first.

## Commands and Buttons

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeMilestag2, SyntheticSelfDecode` | value `0x379`, address `0xD`, command `0x39`, value `0x8123E8`, address `0x1`, command `0x23` |
| `TestDecodeMilestag2, RealSelfDecodeExample` | value `0x379`, address `0xD`, command `0x39` |

## Device State

Unknown. The source exposes the captured or transmitted word; a separate device state model is unverified.

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendMilestag2`.

- `sendMilestag2` passes `repeat` extra repeat(s) to the generic sender for this burst group.

Integrity field details are unverified unless identified in the frame layout or cited sender.

For test vectors and waveform expectations, see the test cases cited below.

## References

- [ir_MilesTag2.cpp](../references/IRremoteESP8266/src/ir_MilesTag2.cpp) (sendMilestag2, decodeMilestag2)
- [ir_MilesTag2_test.cpp](../references/IRremoteESP8266/test/ir_MilesTag2_test.cpp) (TestDecodeMilestag2, SyntheticSelfDecode, TestDecodeMilestag2, RealSelfDecodeExample)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
