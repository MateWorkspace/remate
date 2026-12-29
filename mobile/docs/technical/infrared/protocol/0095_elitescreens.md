# Elite Screens

## Overview

**Statefulness:** Stateless.

The bundled IRremoteESP8266 library identifies this format as `ELITESCREENS`. The relevant implementation entry points are `IRsend::sendElitescreens`, `IRrecv::decodeElitescreens`.

The source identifies Elite Screens Spectrum series, Elite Screens VMAX2 / VMAX2 Plus series, Elite Screens VMAX Plus4 series, Elite Screens Home2 / Home3 series, Elite Screens CineTension2 / CineTension3 series, Elite Screens ZSP-IR-B / ZSP-IR-W remote, Lumene Screens Embassy.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendElitescreens` | 0 µs | 0 µs | 470 µs | 1214 µs | 1214 µs | 470 µs | 0 µs | 29200 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 32 bits.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| address | `0` |
| command | `0` |

- `sendElitescreens` sends `nbits` payload bits from `data`, MSB first.

## Commands and Buttons

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeElitescreens, RealExample` | value `0xFEA3387`, address `0x0`, command `0x0` |
| `TestDecodeElitescreens, SyntheticExample` | value `0xFEA3387`, address `0x0`, command `0x0` |
| `TestDecodeElitescreens, RealExampleNoRepeat` | value `0xFDA2256`, address `0x0`, command `0x0` |

## Device State

Unknown. The source exposes the captured or transmitted word; a separate device state model is unverified.

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendElitescreens`.

The generic dispatch enforces at least 1 additional repeat(s) for the integer-payload path when applicable. Individual senders can apply their own sequence.

- `sendElitescreens` passes `repeat` extra repeat(s) to the generic sender for this burst group.

Integrity field details are unverified unless identified in the frame layout or cited sender.

For test vectors and waveform expectations, see the test cases cited below.

## References

- [ir_EliteScreens.cpp](../references/IRremoteESP8266/src/ir_EliteScreens.cpp) (sendElitescreens, decodeElitescreens)
- [ir_EliteScreens_test.cpp](../references/IRremoteESP8266/test/ir_EliteScreens_test.cpp) (TestDecodeElitescreens, RealExample, TestDecodeElitescreens, SyntheticExample, TestDecodeElitescreens, RealExampleNoRepeat)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
