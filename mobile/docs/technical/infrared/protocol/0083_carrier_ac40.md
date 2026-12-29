# Carrier A/C 40

## Overview

**Statefulness:** Stateless. Provisional for the documented raw command replay. The source does not establish whether the payload carries operating settings.

The bundled IRremoteESP8266 library identifies this format as `CARRIER_AC40`. The relevant implementation entry points are `IRsend::sendCarrierAC40`, `IRrecv::decodeCarrierAC40`.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendCarrierAC40` | 8402 µs | 4166 µs | 547 µs | 1540 µs | 547 µs | 497 µs | 547 µs | 150000 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 40 bits.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| address | `0` |
| command | `0` |

- `sendCarrierAC40` sends `nbits` payload bits from `data`, MSB first.

## Commands and Buttons

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeCarrierAC40, RealExample` | value `0xF03212C0F4`, address `0`, command `0` |
| `TestDecodeCarrierAC40, SyntheticExample` | value `0xF03212C0F4`, address `0`, command `0` |

## Device State

Unknown. See the frame and encoding sections for the payload fields established by the implementation.

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendCarrierAC40`.

The generic dispatch enforces at least 2 additional repeat(s) for the integer-payload path when applicable. Individual senders can apply their own sequence.

- `sendCarrierAC40` passes `repeat` extra repeat(s) to the generic sender for this burst group.

Integrity field details are unverified unless identified in the frame layout or cited sender.

For test vectors and waveform expectations, see the test cases cited below.

## References

- [ir_Carrier.cpp](../references/IRremoteESP8266/src/ir_Carrier.cpp) (sendCarrierAC40, decodeCarrierAC40)
- [ir_Carrier.h](../references/IRremoteESP8266/src/ir_Carrier.h) (state fields, constants, and supported models)
- [ir_Carrier_test.cpp](../references/IRremoteESP8266/test/ir_Carrier_test.cpp) (TestDecodeCarrierAC40, RealExample, TestDecodeCarrierAC40, SyntheticExample)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
