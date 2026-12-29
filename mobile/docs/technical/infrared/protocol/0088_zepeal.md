# Zepeal

## Overview

**Statefulness:** Stateless.

The bundled IRremoteESP8266 library identifies this format as `ZEPEAL`. The relevant implementation entry points are `IRsend::sendZepeal`, `IRrecv::decodeZepeal`.

The source identifies Zepeal DRT-A3311(BG) floor fan, Zepeal DRT-A3311(BG) 5 button remote.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendZepeal` | 2330 µs | 3380 µs | 1300 µs | 420 µs | 420 µs | 1300 µs | 420 µs | 6750 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 16 bits.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| address | `0` |
| command | `0` |

- `sendZepeal` sends `nbits` payload bits from `data`, MSB first.

## Commands and Buttons

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeZepeal, RealExample` | value `0x6C82`, address `0x0`, command `0x0`, value `0x6C81`, value `0x6C84`, value `0x6C88`, value `0x6CC3` |
| `TestDecodeZepeal, SyntheticExample` | value `0x6C81`, address `0x0`, command `0x0`, value `0x6Cff`, value `0xffff` |

## Device State

Unknown. The source exposes the captured or transmitted word; a separate device state model is unverified.

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendZepeal`.

The generic dispatch enforces at least 4 additional repeat(s) for the integer-payload path when applicable. Individual senders can apply their own sequence.

- `sendZepeal` passes `repeat` extra repeat(s) to the generic sender for this burst group.

Integrity field details are unverified unless identified in the frame layout or cited sender.

For test vectors and waveform expectations, see the test cases cited below.

## References

- [ir_Zepeal.cpp](../references/IRremoteESP8266/src/ir_Zepeal.cpp) (sendZepeal, decodeZepeal)
- [ir_Zepeal_test.cpp](../references/IRremoteESP8266/test/ir_Zepeal_test.cpp) (TestDecodeZepeal, RealExample, TestDecodeZepeal, SyntheticExample)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
