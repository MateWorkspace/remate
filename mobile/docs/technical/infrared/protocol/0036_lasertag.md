# Lasertag

## Overview

**Statefulness:** Stateless.

The bundled IRremoteESP8266 library identifies this format as `LASERTAG`. The relevant implementation entry points are `IRsend::sendLasertag`, `IRrecv::decodeLasertag`.

The source identifies Lasertag Phaser emitters.

## Signal and Timing

- `sendLasertag` enables a carrier of 36000 Hz at 25% duty.
- `sendLasertag` also emits protocol-specific pulses outside the generic burst calls: space 333 µs, mark 333 µs, space 100000 µs. Check the sender for loop and branch placement.

## Frame Layout

The library dispatcher reports a default message width of 13 bits.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| address | `data & 0xF` |
| command | `data >> 4` |

## Commands and Buttons

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeLasertag, NormalSyntheticDecodeWithStrict` | value `0x01`, address `0x1`, command `0x0`, value `0x02`, address `0x2`, value `0x06`, address `0x6`, value `0x51`, command `0x5`, value `0x56` |
| `TestDecodeLasertag, RealExamples` | value `0x53`, address `0x3`, command `0x5`, value `0x51`, address `0x1`, value `0x54`, address `0x4`, value `0x0F`, address `0xF`, command `0x0`, value `0x02`, address `0x2`, value `0x01` |

## Device State

Unknown. The source exposes the captured or transmitted word; a separate device state model is unverified.

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendLasertag`.

Integrity field details are unverified unless identified in the frame layout or cited sender.

For test vectors and waveform expectations, see the test cases cited below.

## References

- [ir_Lasertag.cpp](../references/IRremoteESP8266/src/ir_Lasertag.cpp) (sendLasertag, decodeLasertag)
- [ir_Lasertag_test.cpp](../references/IRremoteESP8266/test/ir_Lasertag_test.cpp) (TestDecodeLasertag, NormalSyntheticDecodeWithStrict, TestDecodeLasertag, RealExamples)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
