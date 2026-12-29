# Delonghi A/C

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `DELONGHI_AC`. The relevant implementation entry points are `IRsend::sendDelonghiAc`, `IRrecv::decodeDelonghiAc`.

The source identifies Delonghi PAC A95.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendDelonghiAc` | 8984 µs | 4200 µs | 572 µs | 1558 µs | 572 µs | 510 µs | 572 µs | 100000 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 64 bits.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| command | `0` |
| address | `0` |

- `sendDelonghiAc` sends `nbits` payload bits from `data`, LSB first.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRDelonghiAc` | `setRaw`, `on`, `off`, `setPower`, `setTempUnit`, `setTemp`, `setFan`, `setMode`, `setBoost`, `setSleep`, `setOnTimerEnabled`, `setOnTimer`, `setOffTimerEnabled`, `setOffTimer` |

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeDelonghiAc, SyntheticSelfDecode` | value `0x6900000D0D01FB53`, command `0`, address `0` |
| `TestDecodeDelonghiAc, RealExample` | value `0x6900000D0D01FB53`, command `0`, address `0` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `DelonghiProtocol` | `Temp` (5), `Fan` (2), `Fahrenheit` (1), `Power` (1), `Mode` (3), `Boost` (1), `Sleep` (1), `OnTimer` (1), `OnHours` (5), `OnMins` (6), `OffTimer` (1), `OffHours` (5), `OffMins` (6), `Sum` (8) |

| Native state constant | Value |
| --- | --- |
| `kDelonghiAcTempMinC` | 18 |
| `kDelonghiAcTempMaxC` | 32 |
| `kDelonghiAcTempMinF` | 64 |
| `kDelonghiAcTempMaxF` | 90 |
| `kDelonghiAcTempAutoDryMode` | 0 |
| `kDelonghiAcTempFanMode` | 6 |
| `kDelonghiAcFanAuto` | 0 |
| `kDelonghiAcFanHigh` | 1 |
| `kDelonghiAcFanMedium` | 2 |
| `kDelonghiAcFanLow` | 3 |
| `kDelonghiAcCool` | 0 |
| `kDelonghiAcDry` | 1 |
| `kDelonghiAcFan` | 2 |
| `kDelonghiAcAuto` | 4 |
| `kDelonghiAcTimerMax` | 1439 |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendDelonghiAc`.

- `sendDelonghiAc` passes `repeat` extra repeat(s) to the generic sender for this burst group.

State integrity is implemented by these helpers:

- `IRDelonghiAc::calcChecksum` with result `sum`
- `IRDelonghiAc::validChecksum` uses `calcChecksum` with result `(dp.Sum == IRDelonghiAc::calcChecksum(state))`
- `IRDelonghiAc::checksum` uses `calcChecksum` writes `_.Sum = calcChecksum(_.raw)`

For test vectors and waveform expectations, see the test cases cited below.

## References

- [ir_Delonghi.cpp](../references/IRremoteESP8266/src/ir_Delonghi.cpp) (sendDelonghiAc, decodeDelonghiAc)
- [ir_Delonghi.h](../references/IRremoteESP8266/src/ir_Delonghi.h) (state fields, constants, and supported models)
- [ir_Delonghi_test.cpp](../references/IRremoteESP8266/test/ir_Delonghi_test.cpp) (TestDecodeDelonghiAc, SyntheticSelfDecode, TestDecodeDelonghiAc, RealExample)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
