# Carrier A/C

## Overview

**Statefulness:** Stateless. Provisional for the documented raw command replay. The source does not establish whether the payload carries operating settings.

The bundled IRremoteESP8266 library identifies this format as `CARRIER_AC`. The relevant implementation entry points are `IRsend::sendCarrierAC`, `IRrecv::decodeCarrierAC`.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendCarrierAC` | 8532 µs | 4228 µs | 628 µs | 1320 µs | 628 µs | 532 µs | 628 µs | 20000 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 32 bits.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| address | `data >> 16` |
| command | `data & 0xFFFF` |

- `sendCarrierAC` sends `nbits` payload bits from `temp_data`, MSB first.

## Commands and Buttons

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeCarrierAC, NormalDecodeWithStrict` | value `0x0`, address `0x0`, command `0x0`, value `0xB335ABE2`, address `0xB335`, command `0xABE2` |
| `TestDecodeCarrierAC, RealExamples` | value `0xB335ABE2`, address `0xB335`, command `0xABE2` |

## Device State

Unknown. See the frame and encoding sections for the payload fields established by the implementation.

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendCarrierAC`.

- `sendCarrierAC` passes 0 extra repeat(s) to the generic sender for this burst group.

Consult `invertBits` for integrity validation.

For test vectors and waveform expectations, see the test cases cited below.

## References

- [ir_Carrier.cpp](../references/IRremoteESP8266/src/ir_Carrier.cpp) (sendCarrierAC, decodeCarrierAC)
- [ir_Carrier.h](../references/IRremoteESP8266/src/ir_Carrier.h) (state fields, constants, and supported models)
- [ir_Carrier_test.cpp](../references/IRremoteESP8266/test/ir_Carrier_test.cpp) (TestDecodeCarrierAC, NormalDecodeWithStrict, TestDecodeCarrierAC, RealExamples)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
