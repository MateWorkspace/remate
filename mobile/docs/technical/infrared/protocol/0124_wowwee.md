# Wowwee

## Overview

**Statefulness:** Stateless.

The bundled IRremoteESP8266 library identifies this format as `WOWWEE`. The relevant implementation entry points are `IRsend::sendWowwee`, `IRrecv::decodeWowwee`.

The source identifies WowWee RoboRapter-X.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendWowwee` | 6684 µs | 723 µs | 912 µs | 3259 µs | 912 µs | 723 µs | 912 µs | 100000 µs | 38000 Hz | 33% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 11 bits.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| command | `0` |
| address | `0` |

- `sendWowwee` sends `nbits` payload bits from `data`, MSB first.

## Commands and Buttons

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeWowwee, RealDecode` | value `0x186`, command `0x0`, address `0x0`, value `0x180` |
| `TestDecodeWowwee, SyntheticDecode` | value `0x186`, command `0x0`, address `0x0`, value `0x180` |

## Device State

Unknown. The source exposes the captured or transmitted word; a separate device state model is unverified.

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendWowwee`.

- `sendWowwee` passes `repeat` extra repeat(s) to the generic sender for this burst group.

Integrity field details are unverified unless identified in the frame layout or cited sender.

For test vectors and waveform expectations, see the test cases cited below.

## References

- [ir_Wowwee.cpp](../references/IRremoteESP8266/src/ir_Wowwee.cpp) (sendWowwee, decodeWowwee)
- [ir_Wowwee_test.cpp](../references/IRremoteESP8266/test/ir_Wowwee_test.cpp) (TestDecodeWowwee, RealDecode, TestDecodeWowwee, SyntheticDecode)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
