# Mitsubishi

## Overview

**Statefulness:** Stateless.

The bundled IRremoteESP8266 library identifies this format as `MITSUBISHI`. The relevant implementation entry points are `IRsend::sendMitsubishi`, `IRrecv::decodeMitsubishi`.

The source identifies Mitsubishi TV.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendMitsubishi` | 0 µs | 0 µs | 300 µs | 2100 µs | 300 µs | 900 µs | 300 µs | 28080 µs | 33000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 16 bits.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| address | `0` |
| command | `0` |

- `sendMitsubishi` sends `nbits` payload bits from `data`, MSB first.

## Commands and Buttons

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeMitsubishi, NormalDecodeWithStrict` | value `0xC2B8`, address `0x0`, command `0x0`, value `0x0`, value `0xFFFF` |
| `TestDecodeMitsubishi, NormalDecodeWithRepeatAndStrict` | value `0xC2B8`, address `0x0`, command `0x0` |
| `TestDecodeMitsubishi, DecodeWithNonStrictValues` | bits `8`, value `0x0`, address `0x0`, command `0x0`, bits `64`, value `0xFEDCBA9876543210` |
| `TestDecodeMitsubishi, DecodeGlobalCacheExample` | value `0xE242`, address `0x0`, command `0x0` |

## Device State

Unknown. The source exposes the captured or transmitted word; a separate device state model is unverified.

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendMitsubishi`.

The generic dispatch enforces at least 1 additional repeat(s) for the integer-payload path when applicable. Individual senders can apply their own sequence.

- `sendMitsubishi` passes `repeat` extra repeat(s) to the generic sender for this burst group. The group also has a minimum total duration of 53580 µs.

Integrity field details are unverified unless identified in the frame layout or cited sender.

For test vectors and waveform expectations, see the test cases cited below.

## References

- [ir_Mitsubishi.cpp](../references/IRremoteESP8266/src/ir_Mitsubishi.cpp) (sendMitsubishi, decodeMitsubishi)
- [ir_Mitsubishi.h](../references/IRremoteESP8266/src/ir_Mitsubishi.h) (state fields, constants, and supported models)
- [ir_Mitsubishi_test.cpp](../references/IRremoteESP8266/test/ir_Mitsubishi_test.cpp) (TestDecodeMitsubishi, NormalDecodeWithStrict, TestDecodeMitsubishi, NormalDecodeWithRepeatAndStrict, TestDecodeMitsubishi, DecodeWithNonStrictValues, TestDecodeMitsubishi, DecodeGlobalCacheExample)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
