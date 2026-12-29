# Truma

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `TRUMA`. The relevant implementation entry points are `IRsend::sendTruma`, `IRrecv::decodeTruma`.

The source identifies Truma Aventa A/C, Truma 40091-86700 remote.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendTruma` | 1800 µs | 630 µs | 600 µs | 630 µs | 1200 µs | 630 µs | 600 µs | 100000 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

- `sendTruma` enables a carrier of 38000 Hz at 50% duty.
- `sendTruma` also emits protocol-specific pulses outside the generic burst calls: mark 20200 µs, space 1000 µs. Check the sender for loop and branch placement.

## Frame Layout

The library dispatcher reports a default message width of 56 bits.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| address | `0` |
| command | `0` |

- `sendTruma` sends `nbits` payload bits from `data`, LSB first.

In `TrumaProtocol` byte 1, the source lists these low-to-high bit fields: `Mode` 0–1, `PowerOff` 2, `Fan` 3–5.

In `TrumaProtocol` byte 2, the source lists these low-to-high bit fields: `Temp` 0–4.

In `TrumaProtocol` byte 6, the source lists these low-to-high bit fields: `Sum` 0–7.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRTrumaAc` | `setRaw`, `on`, `off`, `setPower`, `setFan`, `setMode`, `setTemp`, `setQuiet` |

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeTruma, RealExample` | value `0x49ffffffe6e081`, address `0x0`, command `0x0` |
| `TestDecodeTruma, SyntheticExample` | value `0x49ffffffe6e081`, address `0x0`, command `0x0` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `TrumaProtocol` | `Mode` (2), `PowerOff` (1), `Fan` (3), `Temp` (5), `Sum` (8) |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendTruma`.

- `sendTruma` passes 0 extra repeat(s) to the generic sender for this burst group.

State integrity is implemented by these helpers:

- `IRTrumaAc::calcChecksum` with result `sum`
- `IRTrumaAc::validChecksum` uses `calcChecksum` with result `state_copy.Sum == calcChecksum(state)`
- `IRTrumaAc::checksum` uses `calcChecksum` writes `_.Sum = calcChecksum(_.raw)`

For test vectors and waveform expectations, see the test cases cited below.

## References

- [ir_Truma.cpp](../references/IRremoteESP8266/src/ir_Truma.cpp) (sendTruma, decodeTruma)
- [ir_Truma.h](../references/IRremoteESP8266/src/ir_Truma.h) (state fields, constants, and supported models)
- [ir_Truma_test.cpp](../references/IRremoteESP8266/test/ir_Truma_test.cpp) (TestDecodeTruma, RealExample, TestDecodeTruma, SyntheticExample)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
