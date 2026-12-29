# Pioneer

## Overview

**Statefulness:** Stateless.

The bundled IRremoteESP8266 library identifies this format as `PIONEER`. The relevant implementation entry points are `IRsend::sendPioneer`, `IRrecv::decodePioneer`.

The source identifies Pioneer AV Receivers, Pioneer VSX-324 AV Receiver, Pioneer AXD7690 Remote.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendPioneer` | 8506 µs | 4191 µs | 568 µs | 1542 µs | 568 µs | 487 µs | 568 µs | 25181 µs | 40000 Hz | 33% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The usual 64-bit frame contains two 32-bit NEC-style sections. The first section carries the two bytes of the logical address and the second carries the two bytes of the logical command. Each section uses the NEC encoder to add the corresponding complemented bytes.

The library dispatcher reports a default message width of 64 bits.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| command | `code` |
| address | `code` |

- `sendPioneer` sends `nbits - 32` payload bits from `data >> 32`, MSB first.
- `sendPioneer` sends `nbits > 32 ? 32 : nbits` payload bits from `data`, MSB first.

## Commands and Buttons

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodePioneer, SyntheticPioneerDecode` | value `0x659A05FAF50AC53A`, address `0xA6A0`, command `0xAFA3` |
| `TestDecodePioneer, RealExampleLongDecodeSourceButton` | value `0x659A05FAF50AC53A`, address `0xA6A0`, command `0xAFA3` |
| `TestDecodePioneer, SyntheticPioneerMessage` | value `0x659A857AF50A3DC2`, address `0xA6A1`, command `0xAFBC` |
| `TestDecodePioneer, Issue1220` | value `0xA55A38C7A55A38C7`, address `0xA51C`, command `0xA51C` |

## Device State

Unknown. The source exposes the captured or transmitted word; a separate device state model is unverified.

## Encoding and Transmission

Encode the high and low bytes of the logical address as an NEC address and command, then do the same with the logical command. Place the two encoded words in the high and low halves respectively. Transmit them using the Pioneer signal timings. A repeat sends both sections again.

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendPioneer`.

- `sendPioneer` passes 0 extra repeat(s) to the generic sender for this burst group. The group also has a minimum total duration of 84906 µs.

Integrity field details are unverified unless identified in the frame layout or cited sender.

For test vectors and waveform expectations, see the test cases cited below.

## References

- [ir_Pioneer.cpp](../references/IRremoteESP8266/src/ir_Pioneer.cpp) (sendPioneer, decodePioneer)
- [ir_Pioneer_test.cpp](../references/IRremoteESP8266/test/ir_Pioneer_test.cpp) (TestDecodePioneer, SyntheticPioneerDecode, TestDecodePioneer, RealExampleLongDecodeSourceButton, TestDecodePioneer, SyntheticPioneerMessage, TestDecodePioneer, Issue1220)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
