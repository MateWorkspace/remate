# Nikai

## Overview

**Statefulness:** Stateless.

The bundled IRremoteESP8266 library identifies this format as `NIKAI`. The relevant implementation entry points are `IRsend::sendNikai`, `IRrecv::decodeNikai`.

The source identifies Nikai Unknown LCD TV.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendNikai` | 4000 µs | 4000 µs | 500 µs | 1000 µs | 500 µs | 2000 µs | 500 µs | 8500 µs | 38000 Hz | 33% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 24 bits.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| command | `0` |
| address | `0` |

- `sendNikai` sends `nbits` payload bits from `data`, MSB first.

## Commands and Buttons

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeNikai, NormalDecodeWithStrict` | value `0x123456`, value `0x101` |
| `TestDecodeNikai, NormalDecodeWithRepeatAndStrict` | value `0xD5F2A` |
| `TestDecodeNikai, NormalDecodeWithNonStrict` | bits `16`, value `0x0` |
| `TestDecodeNikai, Decode64BitMessages` | bits `64`, value `0xFFFFFFFFFFFFFFFF` |
| `TestDecodeNikai, DecodeExamples` | value `0xD5F2A`, value `0xD0F2F` |

## Device State

Unknown. The source exposes the captured or transmitted word; a separate device state model is unverified.

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendNikai`.

- `sendNikai` passes `repeat` extra repeat(s) to the generic sender for this burst group.

Integrity field details are unverified unless identified in the frame layout or cited sender.

For test vectors and waveform expectations, see the test cases cited below.

## References

- [ir_Nikai.cpp](../references/IRremoteESP8266/src/ir_Nikai.cpp) (sendNikai, decodeNikai)
- [ir_Nikai_test.cpp](../references/IRremoteESP8266/test/ir_Nikai_test.cpp) (TestDecodeNikai, NormalDecodeWithStrict, TestDecodeNikai, NormalDecodeWithRepeatAndStrict, TestDecodeNikai, NormalDecodeWithNonStrict, TestDecodeNikai, Decode64BitMessages, TestDecodeNikai, DecodeExamples)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
