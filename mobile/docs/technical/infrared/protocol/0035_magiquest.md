# MagiQuest

## Overview

**Statefulness:** Stateless.

The bundled IRremoteESP8266 library identifies this format as `MAGIQUEST`. The relevant implementation entry points are `IRsend::sendMagiQuest`, `IRrecv::decodeMagiQuest`.

The source identifies MagiQuest Wand.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendMagiQuest` | 0 µs | 0 µs | 580 µs | 600 µs | 280 µs | 850 µs | 0 µs | 100000 µs | 36000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

Arduino-IRremote instead selects a 38 kHz carrier and derives its mark and space times from a 1,150 µs nominal bit period divided into four integer ticks. A 1 uses two ticks on and two off. A 0 uses one tick on and three off. Both sources suppress a dedicated stop mark.

## Frame Layout

The library dispatcher reports a default message width of 56 bits.

Arduino-IRremote identifies eight leading zeros, a 31-bit wand identifier, a 9-bit gesture magnitude, and an 8-bit checksum, in that order.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| address | `data >> 16` |
| command | `data & 0xFFFF` |

- `sendMagiQuest` sends `nbits` payload bits from `data`, MSB first.

## Commands and Buttons

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeMagiQuest, NormalDecodeWithStrict` | value `0x0`, address `0x0`, command `0x0`, value `0x10001`, address `0x1`, command `0x1`, value `0x12345678ABCD`, address `0x12345678`, command `0xABCD` |
| `TestDecodeMagiQuest, RealExamples` | value `0x560F40020455`, address `0x560F4002`, command `0x0455` |

## Device State

The frame identifies the wand and carries a gesture magnitude. Arduino-IRremote reports magnitude as its decoded command. IRremoteESP8266 exports the low 16 bits as command, which include both checksum and magnitude bits.

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendMagiQuest`.

- `sendMagiQuest` passes `repeat` extra repeat(s) to the generic sender for this burst group.

The Arduino sender computes an 8-bit two's-complement checksum. Sum the four bytes of the 31-bit wand ID shifted left one bit and both bytes of the nine-bit magnitude, then negate the sum modulo 256. Transmit the checksum after the magnitude.

For test vectors and waveform expectations, see the test cases cited below.

## References

- [Arduino-IRremote ir_MagiQuest.hpp](../references/Arduino-IRremote/src/ir_MagiQuest.hpp) (field widths, symbol timing, structured sender, and checksum)

- [ir_Magiquest.cpp](../references/IRremoteESP8266/src/ir_Magiquest.cpp) (sendMagiQuest, decodeMagiQuest)
- [ir_Magiquest.h](../references/IRremoteESP8266/src/ir_Magiquest.h) (state fields, constants, and supported models)
- [ir_Magiquest_test.cpp](../references/IRremoteESP8266/test/ir_Magiquest_test.cpp) (TestDecodeMagiQuest, NormalDecodeWithStrict, TestDecodeMagiQuest, RealExamples)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
