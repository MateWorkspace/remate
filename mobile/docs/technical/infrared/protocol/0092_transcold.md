# Transcold

## Overview

**Statefulness:** Stateful. Normal frames carry operating settings. Dedicated off and feature-toggle messages preserve the other settings.

The bundled IRremoteESP8266 library identifies this format as `TRANSCOLD`. The relevant implementation entry points are `IRsend::sendTranscold`, `IRrecv::decodeTranscold`.

The source identifies Transcold M1-F-NO-6 A/C.

## Signal and Timing

- `sendTranscold` enables a carrier of 38000 Hz at 50% duty.
- `sendTranscold` sends bit 1 as 555 µs mark / 3556 µs space and bit 0 as 555 µs mark / 1526 µs space in this data group.
- `sendTranscold` also emits protocol-specific pulses outside the generic burst calls: mark 5944 µs, space 7563 µs, mark 555 µs, space 100000 µs. Check the sender for loop and branch placement.

## Frame Layout

The library dispatcher reports a default message width of 24 bits.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| address | `0` |
| command | `0` |

- `sendTranscold` sends `16` bits from `both`; bit-order flag `true` is true for MSB first.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRTranscoldAc` | `setRaw`, `setTemp`, `setPower`, `on`, `off`, `setSwing`, `setMode`, `setFan` |

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeTranscold, RealExample` | value `0xE96554`, command `0x0`, address `0x0` |
| `TestDecodeTranscold, SyntheticExample` | value `0xE96554`, command `0x0`, address `0x0` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `TranscoldProtocol` | `Temp` (4), `Mode` (4), `Fan` (4) |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendTranscold`.

Consult `invertBits` for integrity validation.

For test vectors and waveform expectations, see the test cases cited below.

## References

- [ir_Transcold.cpp](../references/IRremoteESP8266/src/ir_Transcold.cpp) (sendTranscold, decodeTranscold)
- [ir_Transcold.h](../references/IRremoteESP8266/src/ir_Transcold.h) (state fields, constants, and supported models)
- [ir_Transcold_test.cpp](../references/IRremoteESP8266/test/ir_Transcold_test.cpp) (TestDecodeTranscold, RealExample, TestDecodeTranscold, SyntheticExample)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
