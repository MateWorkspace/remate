# Epson

## Overview

**Statefulness:** Stateless.

The bundled IRremoteESP8266 library identifies this format as `EPSON`. The relevant implementation entry points are `IRsend::sendEpson`, `IRrecv::decodeEpson`.

The source identifies Epson EN-TW9100W Projector, Epson VS230 Projector, Epson VS330 Projector, Epson EX3220 Projector, Epson EX5220 Projector, Epson EX5230 Projector, Epson EX6220 Projector, Epson EX7220 Projector.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendEpson` | `kNecHdrMark` | `kNecHdrSpace` | `kNecBitMark` | `kNecOneSpace` | `kNecBitMark` | `kNecZeroSpace` | `kNecBitMark` | `kNecMinGap` | 38000 Hz | 33% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 32 bits.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| command | `reverseBits(command, 8)` |
| address | `reverseBits(address, 8)` |
| address | `reverseBits((data >> 16) & UINT16_MAX, 16)` |

- `sendEpson` sends `nbits` payload bits from `data`, MSB first.

## Commands and Buttons

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeEpson, SyntheticSelfDecode` | value `0xC1AA09F6`, address `0x5583`, command `0x90` |
| `TestDecodeEpson, RealMessageDecode` | value `0xC1AA09F6`, address `0x5583`, command `0x90` |
| `TestDecodeEpson, RequiresARepeat` | value `0xC1AA09F6`, address `0x5583`, command `0x90` |
| `TestDecodeEpson, DecodeOnlyIfRepeatIsTheSame` | value `0xC1AA09F6`, address `0x5583`, command `0x90` |

## Device State

Unknown. The source exposes the captured or transmitted word; a separate device state model is unverified.

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendEpson`.

The generic dispatch enforces at least 2 additional repeat(s) for the integer-payload path when applicable. Individual senders can apply their own sequence.

- `sendEpson` passes `repeat` extra repeat(s) to the generic sender for this burst group. The group also has a minimum total duration of `kNecMinCommandLength`.

Integrity field details are unverified unless identified in the frame layout or cited sender.

For test vectors and waveform expectations, see the test cases cited below.

## References

- [ir_Epson.cpp](../references/IRremoteESP8266/src/ir_Epson.cpp) (sendEpson, decodeEpson)
- [ir_Epson_test.cpp](../references/IRremoteESP8266/test/ir_Epson_test.cpp) (TestDecodeEpson, SyntheticSelfDecode, TestDecodeEpson, RealMessageDecode, TestDecodeEpson, RequiresARepeat, TestDecodeEpson, DecodeOnlyIfRepeatIsTheSame)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
