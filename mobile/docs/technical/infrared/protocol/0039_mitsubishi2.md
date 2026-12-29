# Mitsubishi 2

## Overview

**Statefulness:** Stateless.

The bundled IRremoteESP8266 library identifies this format as `MITSUBISHI2`. The relevant implementation entry points are `IRsend::sendMitsubishi2`, `IRrecv::decodeMitsubishi2`.

The source identifies Mitsubishi HC3000 Projector.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendMitsubishi2` | 8400 µs | 4200 µs | 560 µs | 1560 µs | 560 µs | 520 µs | 560 µs | 4200 µs | 33000 Hz | 50% |
| `sendMitsubishi2` | 0 µs | 0 µs | 560 µs | 1560 µs | 560 µs | 520 µs | 560 µs | 28500 µs | 33000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 16 bits.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| address | `GETBITS64(results->value, nbits / 2, nbits / 2)` |
| command | `GETBITS64(results->value, 0, nbits / 2)` |

- `sendMitsubishi2` sends `nbits / 2` payload bits from `data >> (nbits / 2)`, MSB first.
- `sendMitsubishi2` sends `nbits / 2` payload bits from `data & ((1 << (nbits / 2)) - 1)`, MSB first.

## Commands and Buttons

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeMitsubishi2, DecodeSyntheticExamples` | value `0xF82`, address `0xF`, command `0x82`, value `0x0`, address `0x0`, command `0x0`, value `0x1234`, address `0x12`, command `0x34` |
| `TestDecodeMitsubishi2, DecodeRealExample` | value `0xF82`, address `0xF`, command `0x82` |

## Device State

Unknown. The source exposes the captured or transmitted word; a separate device state model is unverified.

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendMitsubishi2`.

The generic dispatch enforces at least 1 additional repeat(s) for the integer-payload path when applicable. Individual senders can apply their own sequence.

- `sendMitsubishi2` passes 0 extra repeat(s) to the generic sender for this burst group.

Integrity field details are unverified unless identified in the frame layout or cited sender.

For test vectors and waveform expectations, see the test cases cited below.

## References

- [ir_Mitsubishi.cpp](../references/IRremoteESP8266/src/ir_Mitsubishi.cpp) (sendMitsubishi2, decodeMitsubishi2)
- [ir_Mitsubishi.h](../references/IRremoteESP8266/src/ir_Mitsubishi.h) (state fields, constants, and supported models)
- [ir_Mitsubishi_test.cpp](../references/IRremoteESP8266/test/ir_Mitsubishi_test.cpp) (TestDecodeMitsubishi2, DecodeSyntheticExamples, TestDecodeMitsubishi2, DecodeRealExample)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
