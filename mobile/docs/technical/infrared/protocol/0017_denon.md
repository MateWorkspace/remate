# Denon

## Overview

**Statefulness:** Stateless.

The bundled IRremoteESP8266 library identifies this format as `DENON`. The relevant implementation entry points are `IRsend::sendDenon`, `IRrecv::decodeDenon`.

The source identifies Denon AVR-3801 A/V receiver as a probable match.

The ESP8266 sender also accepts a 48-bit Panasonic-style Denon variant and a legacy 14-bit API input. Arduino documents and implements the 15-bit Denon and Sharp branch with selectable frame markers.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendPanasonic64` | 3456 µs | 1728 µs | 432 µs | 1296 µs | 432 µs | 432 µs | 432 µs | 74736 µs | 36700 Hz | 50% |
| `sendSharpRaw` | 0 µs | 0 µs | 260 µs | 1820 µs | 260 µs | 780 µs | 260 µs | 43602 µs | 38000 Hz | 33% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 15 bits.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| address | `0` |
| command | `0` |

- `sendPanasonic64` sends `nbits` payload bits from `data`, MSB first.
- `sendSharpRaw` sends `nbits` payload bits from `tempdata`, MSB first.

## Commands and Buttons

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeDenon, NormalDecodeWithStrict` | value `0x2278`, address `0x2`, command `0x79`, value `0x1278`, address `0x0`, command `0x0`, value `0x2A4C028D6CE3`, address `0x2A4C`, command `0x028D6CE3` |
| `TestDecodeDenon, DecodeGlobalCacheExample` | value `0x2278`, address `0x2`, command `0x79`, value `0x2A4C028D6CE3`, address `0x2A4C`, command `0x028D6CE3` |

## Device State

Unknown. The source exposes the captured or transmitted word; a separate device state model is unverified.

## Encoding and Transmission

For the 15-bit Arduino path, transmit five address bits, eight command bits, and a two-bit frame marker, each field LSB first. Denon uses marker 0. Invert the command and marker while preserving the address for the paired frame. Arduino sends a normal and inverted pair per requested command, spaced by 45 ms, and appends a final normal frame. The ESP8266 path delegates to its Sharp-style two-frame raw sender for this width.

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendDenon`.

The wrapper calls `IRsend::sendPanasonic64`, `IRsend::sendSharpRaw` for nested encoding or transmission.

- `sendPanasonic64` passes `repeat` extra repeat(s) to the generic sender for this burst group. The group also has a minimum total duration of 163296 µs.
- `sendSharpRaw` passes 0 extra repeat(s) to the generic sender for this burst group.

Integrity field details are unverified unless identified in the frame layout or cited sender.

For test vectors and waveform expectations, see the test cases cited below.

## References

- [Arduino-IRremote ir_Denon.hpp](../references/Arduino-IRremote/src/ir_Denon.hpp) (15-bit framing, marker, and measured RC-1081 repeat sequence)

- [ir_Denon.cpp](../references/IRremoteESP8266/src/ir_Denon.cpp) (sendDenon, decodeDenon)
- [ir_Panasonic.cpp](../references/IRremoteESP8266/src/ir_Panasonic.cpp) (sendPanasonic64)
- [ir_Sharp.cpp](../references/IRremoteESP8266/src/ir_Sharp.cpp) (sendSharpRaw)
- [ir_Panasonic.h](../references/IRremoteESP8266/src/ir_Panasonic.h) (state fields, constants, and supported models)
- [ir_Sharp.h](../references/IRremoteESP8266/src/ir_Sharp.h) (state fields, constants, and supported models)
- [ir_Denon_test.cpp](../references/IRremoteESP8266/test/ir_Denon_test.cpp) (TestDecodeDenon, NormalDecodeWithStrict, TestDecodeDenon, DecodeGlobalCacheExample)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
