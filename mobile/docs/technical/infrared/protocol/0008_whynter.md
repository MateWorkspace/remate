# Whynter

## Overview

**Statefulness:** Stateless. Provisional for the documented raw command replay. The source does not establish whether the payload carries operating settings.

The bundled IRremoteESP8266 library identifies this format as `WHYNTER`. The relevant implementation entry points are `IRsend::sendWhynter`, `IRrecv::decodeWhynter`.

The source identifies Whynter ARC-110WD A/C.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendWhynter` | 2850 µs | 2850 µs | 750 µs | 2150 µs | 750 µs | 750 µs | 750 µs | 12200 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

- `sendWhynter` enables a carrier of 38000 Hz at 50% duty.
- `sendWhynter` also emits protocol-specific pulses outside the generic burst calls: mark 750 µs, space 750 µs. Check the sender for loop and branch placement.

## Frame Layout

The library dispatcher reports a default message width of 32 bits.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| address | `0` |
| command | `0` |

- `sendWhynter` sends `nbits` payload bits from `data`, MSB first.

## Commands and Buttons

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeWhynter, NormalDecodeWithStrict` | value `0x87654321`, address `0x0`, command `0x0` |
| `TestDecodeWhynter, NormalDecodeWithRepeatAndStrict` | value `0x87654321` |
| `TestDecodeWhynter, DecodeWithNonStrictSizes` | bits `8`, value `0x12`, address `0x0`, command `0x0`, bits `40`, value `0x1234567890` |
| `TestDecodeWhynter, Decode64BitMessages` | bits `64`, value `0xFFFFFFFFFFFFFFFF`, address `0x0`, command `0x0` |

## Device State

Unknown. The source exposes the captured or transmitted word; a separate device state model is unverified.

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendWhynter`.

- `sendWhynter` passes 0 extra repeat(s) to the generic sender for this burst group. The group also has a minimum total duration of 106500 µs.

Integrity field details are unverified unless identified in the frame layout or cited sender.

For test vectors and waveform expectations, see the test cases cited below.

## References

- [ir_Whynter.cpp](../references/IRremoteESP8266/src/ir_Whynter.cpp) (sendWhynter, decodeWhynter)
- [ir_Whynter_test.cpp](../references/IRremoteESP8266/test/ir_Whynter_test.cpp) (TestDecodeWhynter, NormalDecodeWithStrict, TestDecodeWhynter, NormalDecodeWithRepeatAndStrict, TestDecodeWhynter, DecodeWithNonStrictSizes, TestDecodeWhynter, Decode64BitMessages)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
