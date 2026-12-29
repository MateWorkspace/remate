# Multibrackets

## Overview

**Statefulness:** Stateless.

The bundled IRremoteESP8266 library identifies this format as `MULTIBRACKETS`. The relevant implementation entry points are `IRsend::sendMultibrackets`, `IRrecv::decodeMultibrackets`.

The source identifies Multibrackets Motorized Swing mount large - 4500.

## Signal and Timing

- `sendMultibrackets` enables a carrier of 38000 Hz at 50% duty.
- `sendMultibrackets` also emits protocol-specific pulses outside the generic burst calls: mark 15000 µs, space 5000 µs, mark 5000 µs, space 30000 µs. Check the sender for loop and branch placement.

## Frame Layout

The library dispatcher reports a default message width of 8 bits.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| address | `0` |
| command | `0` |

## Commands and Buttons

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeMultibrackets, RealExample` | value `0x87`, address `0x0`, command `0x0`, value `0xD4` |
| `TestDecodeMultibrackets, SyntheticExample` | value `0x87`, address `0x0`, command `0x0` |
| `TestDecodeMultibrackets, ShortNoRepeatExample` | value `0x87`, address `0x0`, command `0x0` |

## Device State

Unknown. See the frame and encoding sections for the payload fields established by the implementation.

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendMultibrackets`.

The generic dispatch enforces at least 1 additional repeat(s) for the integer-payload path when applicable. Individual senders can apply their own sequence.

Integrity field details are unverified unless identified in the frame layout or cited sender.

For test vectors and waveform expectations, see the test cases cited below.

## References

- [ir_Multibrackets.cpp](../references/IRremoteESP8266/src/ir_Multibrackets.cpp) (sendMultibrackets, decodeMultibrackets)
- [ir_Multibrackets_test.cpp](../references/IRremoteESP8266/test/ir_Multibrackets_test.cpp) (TestDecodeMultibrackets, RealExample, TestDecodeMultibrackets, SyntheticExample, TestDecodeMultibrackets, ShortNoRepeatExample)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
