# Vestel A/C

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `VESTEL_AC`. The relevant implementation entry points are `IRsend::sendVestelAc`, `IRrecv::decodeVestelAc`.

The source identifies Vestel BIOX CXP-9 A/C (9K BTU).

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendVestelAc` | 3110 µs | 9066 µs | 520 µs | 1535 µs | 520 µs | 480 µs | 520 µs | 100000 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 56 bits.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| address | `0` |
| command | `0` |

- `sendVestelAc` sends `nbits` payload bits from `data`, LSB first.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRVestelAc` | `setRaw`, `on`, `off`, `setPower`, `setTemp`, `setFan`, `setMode`, `setAuto`, `setTimerActive`, `setTimer`, `setTime`, `setOnTimerActive`, `setOnTimer`, `setOffTimerActive`, `setOffTimer`, `setSleep`, `setTurbo`, `setIon`, `setSwing` |

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeVestelAc, NormalDecodeWithStrict` | address `0`, command `0` |
| `TestDecodeVestelAc, RealNormalExample` | address `0`, command `0` |
| `TestDecodeVestelAc, RealTimerExample` | address `0`, command `0` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `VestelProtocol` | `Signature` (12), `CmdSum` (8), `Swing` (4), `TurboSleep` (4), `Temp` (4), `Fan` (4), `Mode` (3), `Ion` (1), `Power` (2), `UseCmd` (1), `TimeSum` (8), `OffTenMins` (3), `OffHours` (5), `OnTenMins` (3), `OnHours` (5), `Hours` (5), `OnTimer` (1), `OffTimer` (1), `Timer` (1), `Minutes` (8) |

| Native state constant | Value |
| --- | --- |
| `kVestelAcMinTempH` | 16 |
| `kVestelAcMinTempC` | 18 |
| `kVestelAcMaxTemp` | 30 |
| `kVestelAcAuto` | 0 |
| `kVestelAcCool` | 1 |
| `kVestelAcDry` | 2 |
| `kVestelAcFan` | 3 |
| `kVestelAcHeat` | 4 |
| `kVestelAcFanAuto` | 1 |
| `kVestelAcFanLow` | 5 |
| `kVestelAcFanMed` | 9 |
| `kVestelAcFanHigh` | 11 |
| `kVestelAcFanAutoCool` | 12 |
| `kVestelAcFanAutoHot` | 13 |
| `kVestelAcSleep` | 3 |
| `kVestelAcTurbo` | 7 |
| `kVestelAcSwing` | 10 |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendVestelAc`.

- `sendVestelAc` passes `repeat` extra repeat(s) to the generic sender for this burst group.

State integrity is implemented by these helpers:

- `IRVestelAc::calcChecksum` with result `0xFF - countBits(GETBITS64(state, 20, 44), 44, true, 2)`
- `IRVestelAc::validChecksum` uses `calcChecksum` with result `vp.CmdSum == IRVestelAc::calcChecksum(state)`
- `IRVestelAc::checksum` uses `calcChecksum` writes `_.CmdSum = calcChecksum(_.cmdState)`, `_.TimeSum = calcChecksum(_.timeState)`

For test vectors and waveform expectations, see the test cases cited below.

## References

- [ir_Vestel.cpp](../references/IRremoteESP8266/src/ir_Vestel.cpp) (sendVestelAc, decodeVestelAc)
- [ir_Vestel.h](../references/IRremoteESP8266/src/ir_Vestel.h) (state fields, constants, and supported models)
- [ir_Vestel_test.cpp](../references/IRremoteESP8266/test/ir_Vestel_test.cpp) (TestDecodeVestelAc, NormalDecodeWithStrict, TestDecodeVestelAc, RealNormalExample, TestDecodeVestelAc, RealTimerExample)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
