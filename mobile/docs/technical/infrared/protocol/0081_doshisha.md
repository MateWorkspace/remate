# Doshisha

## Overview

**Statefulness:** Stateless.

The bundled IRremoteESP8266 library identifies this format as `DOSHISHA`. The relevant implementation entry points are `IRsend::sendDoshisha`, `IRrecv::decodeDoshisha`.

The source identifies Doshisha CZ-S32D LED Light, Doshisha CZ-S38D LED Light, Doshisha CZ-S50D LED Light, Doshisha RCZ01 remote.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendDoshisha` | 3412 µs | 1722 µs | 420 µs | 1310 µs | 420 µs | 452 µs | 420 µs | 100000 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 40 bits.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| command | `data & kRcz01CommandMask` |
| address | `data & kRcz01ChannelMask` |

- `sendDoshisha` sends `nbits` payload bits from `data`, MSB first.

## Commands and Buttons

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeDoshisha, RealExample` | value `0x800B3048A5`, command `0xA4`, value `0x800B3048A1`, command `0xA0`, value `0x800B3048A0` |
| `TestDecodeDoshisha, SyntheticExample` | value `0x800B3048A5`, command `0xA4`, value `0x800B3048D0`, command `0xD0` |

## Device State

Unknown. The source exposes the captured or transmitted word; a separate device state model is unverified.

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendDoshisha`.

- `sendDoshisha` passes `repeat` extra repeat(s) to the generic sender for this burst group.

Integrity field details are unverified unless identified in the frame layout or cited sender.

For test vectors and waveform expectations, see the test cases cited below.

## References

- [ir_Doshisha.cpp](../references/IRremoteESP8266/src/ir_Doshisha.cpp) (sendDoshisha, decodeDoshisha)
- [ir_Doshisha_test.cpp](../references/IRremoteESP8266/test/ir_Doshisha_test.cpp) (TestDecodeDoshisha, RealExample, TestDecodeDoshisha, SyntheticExample)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
