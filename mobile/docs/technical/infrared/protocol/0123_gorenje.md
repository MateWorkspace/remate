# Gorenje

## Overview

**Statefulness:** Stateless. Provisional for the documented raw command replay. The cooker hood payload fields are unverified.

The bundled IRremoteESP8266 library identifies this format as `GORENJE`. The relevant implementation entry points are `IRsend::sendGorenje`, `IRrecv::decodeGorenje`.

The source identifies Gorenje DKF 2600 MWT Cooker Hood.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendGorenje` | 0 µs | 0 µs | 1300 µs | 5700 µs | 1300 µs | 1700 µs | 1300 µs | 100000 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 8 bits.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| command | `0` |
| address | `0` |

- `sendGorenje` sends `nbits` payload bits from `data`, MSB first.

## Commands and Buttons

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeGorenjeSyntheticSendTestFixture, SyntheticExample` | address `0x0`, command `0x0` |
| `TestDecodeGorenjeReceiveTestFixture, RealExample` | address `0x0`, command `0x0` |

## Device State

Unknown. The source exposes the captured or transmitted word; a separate device state model is unverified.

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendGorenje`.

- `sendGorenje` passes `repeat` extra repeat(s) to the generic sender for this burst group.

Integrity field details are unverified unless identified in the frame layout or cited sender.

For test vectors and waveform expectations, see the test cases cited below.

## References

- [ir_Gorenje.cpp](../references/IRremoteESP8266/src/ir_Gorenje.cpp) (sendGorenje, decodeGorenje)
- [ir_Gorenje_test.cpp](../references/IRremoteESP8266/test/ir_Gorenje_test.cpp) (TestDecodeGorenjeSyntheticSendTestFixture, SyntheticExample, TestDecodeGorenjeReceiveTestFixture, RealExample)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
