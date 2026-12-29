# Technibel A/C

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `TECHNIBEL_AC`. The relevant implementation entry points are `IRsend::sendTechnibelAc`, `IRrecv::decodeTechnibelAc`.

The source identifies Technibel IRO PLUS.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendTechnibelAc` | 8836 µs | 4380 µs | 523 µs | 1696 µs | 523 µs | 564 µs | 523 µs | 100000 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 56 bits.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| command | `0` |
| address | `0` |

- `sendTechnibelAc` sends `nbits` payload bits from `data`, MSB first.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRTechnibelAc` | `setRaw`, `on`, `off`, `setPower`, `setTempUnit`, `setTemp`, `setFan`, `setMode`, `setSwing`, `setSleep`, `setTimerEnabled`, `setTimer` |

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeTechnibelAc, SyntheticSelfDecode` | value `0x1881221200004B`, command `0`, address `0` |
| `TestDecodeTechnibelAc, RealExample` | value `0x1881221200004B`, command `0`, address `0` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `TechnibelProtocol` | `Sum` (8), `Footer` (8), `TimerHours` (5), `Temp` (7), `Fan` (3), `Sleep` (1), `Swing` (1), `UseFah` (1), `TimerEnable` (1), `Mode` (4), `FanChange` (1), `TempChange` (1), `TimerChange` (1), `Power` (1), `Header` (8) |

| Native state constant | Value |
| --- | --- |
| `kTechnibelAcTimerHoursOffset` | 16 |
| `kTechnibelAcTimerMax` | 24 |
| `kTechnibelAcTempMinC` | 16 |
| `kTechnibelAcTempMaxC` | 31 |
| `kTechnibelAcTempMinF` | 61 |
| `kTechnibelAcTempMaxF` | 88 |
| `kTechnibelAcFanSize` | 4 |
| `kTechnibelAcFanLow` | 1 |
| `kTechnibelAcFanMedium` | 2 |
| `kTechnibelAcFanHigh` | 4 |
| `kTechnibelAcCool` | 1 |
| `kTechnibelAcDry` | 2 |
| `kTechnibelAcFan` | 4 |
| `kTechnibelAcHeat` | 8 |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendTechnibelAc`.

- `sendTechnibelAc` passes `repeat` extra repeat(s) to the generic sender for this burst group.

State integrity is implemented by these helpers:

- `IRTechnibelAc::calcChecksum` with result `~sum + 1`
- `IRTechnibelAc::validChecksum` uses `calcChecksum` with result `calcChecksum(state) == p.Sum`
- `IRTechnibelAc::checksum` uses `calcChecksum` writes `_.Sum = calcChecksum(_.raw)`

For test vectors and waveform expectations, see the test cases cited below.

## References

- [ir_Technibel.cpp](../references/IRremoteESP8266/src/ir_Technibel.cpp) (sendTechnibelAc, decodeTechnibelAc)
- [ir_Technibel.h](../references/IRremoteESP8266/src/ir_Technibel.h) (state fields, constants, and supported models)
- [ir_Technibel_test.cpp](../references/IRremoteESP8266/test/ir_Technibel_test.cpp) (TestDecodeTechnibelAc, SyntheticSelfDecode, TestDecodeTechnibelAc, RealExample)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
