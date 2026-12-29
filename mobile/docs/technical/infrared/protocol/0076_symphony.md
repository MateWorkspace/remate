# Symphony

## Overview

**Statefulness:** Stateless.

The bundled IRremoteESP8266 library identifies this format as `SYMPHONY`. The relevant implementation entry points are `IRsend::sendSymphony`, `IRrecv::decodeSymphony`.

The source identifies Symphony Air Cooler 3Di, SamHop SM3015 Fan Remote Control, SamHop SM5021 Encoder chip, SamHop SM5032 Decoder chip, Blyss Owen-SW-5 3 Fan, Blyss WP-YK8 090218 remote, Westinghouse Ceiling fan, Westinghouse 78095 Remote, Satellite Electronic ID6 Remote, Satellite Electronic JY199I Fan driver, Satellite Electronic JY199I-L Fan driver, SilverCrest SSVS 85 A1 Fan.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendSymphony` | 0 µs | 0 µs | 1250 µs | 400 µs | 400 µs | 1250 µs | 0 µs | 6600 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 12 bits.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| address | `0` |
| command | `0` |

- `sendSymphony` sends `nbits` payload bits from `data`, MSB first.

## Commands and Buttons

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeSymphony, SyntheticSelfDecode` | value `0x123`, address `0`, command `0` |
| `TestDecodeSymphony, RealMessageDecode` | value `0xD90`, address `0x0`, command `0x0`, value `0xD82` |
| `TestDecodeSymphony, RealMessageSentViaLibrary` | value `0xD90`, address `0x0`, command `0x0` |
| `TestDecodeSymphony, Issue1105` | value `0xC01`, address `0x0`, command `0x0` |

## Device State

Unknown. The source exposes the captured or transmitted word; a separate device state model is unverified.

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendSymphony`.

The generic dispatch enforces at least 3 additional repeat(s) for the integer-payload path when applicable. Individual senders can apply their own sequence.

- `sendSymphony` passes `repeat` extra repeat(s) to the generic sender for this burst group.

Integrity field details are unverified unless identified in the frame layout or cited sender.

For test vectors and waveform expectations, see the test cases cited below.

## References

- [ir_Symphony.cpp](../references/IRremoteESP8266/src/ir_Symphony.cpp) (sendSymphony, decodeSymphony)
- [ir_Symphony_test.cpp](../references/IRremoteESP8266/test/ir_Symphony_test.cpp) (TestDecodeSymphony, SyntheticSelfDecode, TestDecodeSymphony, RealMessageDecode, TestDecodeSymphony, RealMessageSentViaLibrary, TestDecodeSymphony, Issue1105)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
