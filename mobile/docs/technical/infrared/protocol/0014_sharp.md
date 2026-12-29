# Sharp

## Overview

**Statefulness:** Stateless.

The bundled IRremoteESP8266 library identifies this format as `SHARP`. The relevant implementation entry points are `IRsend::sendSharpRaw`, `IRrecv::decodeSharp`.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendSharpRaw` | 0 µs | 0 µs | 260 µs | 1820 µs | 260 µs | 780 µs | 260 µs | 43602 µs | 38000 Hz | 33% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 15 bits.

The packed frame contains five address bits, eight command bits, one expansion bit, and one check bit in that order. The packed word is sent most significant bit first. The normal decoder reverses the address and command fields to return their logical values.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| address | `reverseBits(data, nbits) & kSharpAddressMask` |
| command | `reverseBits((data >> 2) & kSharpCommandMask, kSharpCommandBits)` |

- `sendSharpRaw` sends `nbits` payload bits from `tempdata`, MSB first.

## Commands and Buttons

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeSharp, NormalDecodeWithStrict` | value `0x454A`, address `0x11`, command `0x4A`, value `0x7266`, address `0x07`, command `0x99`, value `0x4202`, address `0x1`, command `0x1` |
| `TestDecodeSharp, NormalDecodeWithRepeatAndStrict` | value `0x7266`, address `0x07`, command `0x99` |
| `TestDecodeSharp, DecodeWithNonStrict` | bits `8`, value `0x0`, address `0x0`, command `0x0`, bits `32`, value `0x12345678`, address `0x8`, command `0x79` |
| `TestDecodeSharp, Decode64BitMessages` | bits `64`, value `0xFFFFFFFFFFFFFFFF`, address `0x1F`, command `0xFF` |
| `TestDecodeSharp, DecodeGlobalCacheExample` | value `0x454A`, address `0x11`, command `0x4A` |

## Device State

Unknown. The source exposes the captured or transmitted word; a separate device state model is unverified.

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendSharpRaw`.

Each transmission contains two frames. Send the packed word, then send a second copy with all ten non-address bits inverted. Requested repeats replay this pair. The address-and-command wrapper sets expansion to 1 and check to 0.

Arduino-IRremote exposes Sharp frame markers 1 and 2 through `sendSharp` and `sendSharp2`. Its shared Denon/Sharp sender packs logical address and command fields for LSB-first wire output. It sends normal and inverted pairs separated by 45 ms and adds a final normal frame.

- `sendSharpRaw` passes 0 extra repeat(s) to the generic sender for this burst group.

Integrity field details are unverified unless identified in the frame layout or cited sender.

For test vectors and waveform expectations, see the test cases cited below.

## References

- [Arduino-IRremote ir_Denon.hpp](../references/Arduino-IRremote/src/ir_Denon.hpp) (Sharp variants, frame marker and repeat implementation)

- [ir_Sharp.cpp](../references/IRremoteESP8266/src/ir_Sharp.cpp) (sendSharpRaw, decodeSharp)
- [ir_Sharp.h](../references/IRremoteESP8266/src/ir_Sharp.h) (state fields, constants, and supported models)
- [ir_Sharp_test.cpp](../references/IRremoteESP8266/test/ir_Sharp_test.cpp) (TestDecodeSharp, NormalDecodeWithStrict, TestDecodeSharp, NormalDecodeWithRepeatAndStrict, TestDecodeSharp, DecodeWithNonStrict, TestDecodeSharp, Decode64BitMessages, TestDecodeSharp, DecodeGlobalCacheExample)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
