# Electra A/C

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `ELECTRA_AC`. The relevant implementation entry points are `IRsend::sendElectraAC`, `IRrecv::decodeElectraAC`.

The source identifies AUX KFR-35GW/BpNFW=3 A/C, AUX YKR-T/011 remote, Electra Classic INV 17 / AXW12DCS A/C, Electra YKR-M/003E remote, Frigidaire FGPC102AB1 A/C, Subtropic SUB-07HN1_18Y A/C, Subtropic YKR-H/102E remote, Centek SCT-65Q09 A/C, Centek YKR-P/002E remote, AEG Chillflex Pro AXP26U338CW A/C, Electrolux YKR-H/531E A/C.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendElectraAC` | 9166 µs | 4470 µs | 646 µs | 1647 µs | 646 µs | 547 µs | 646 µs | 100000 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 104 bits.

- `sendElectraAC` sends `nbytes` payload bytes from `data`, LSB first within each byte, in buffer order.

In `ElectraProtocol` byte 1, the source lists these low-to-high bit fields: `SwingV` 0–2, `Temp` 3–7.

In `ElectraProtocol` byte 2, the source lists these low-to-high bit fields: `SwingH` 5–7.

In `ElectraProtocol` byte 3, the source lists these low-to-high bit fields: `SensorUpdate` 6.

In `ElectraProtocol` byte 4, the source lists these low-to-high bit fields: `Fan` 5–7.

In `ElectraProtocol` byte 5, the source lists these low-to-high bit fields: `Turbo` 6, `Quiet` 7.

In `ElectraProtocol` byte 6, the source lists these low-to-high bit fields: `IFeel` 3, `Mode` 5–7.

In `ElectraProtocol` byte 7, the source lists these low-to-high bit fields: `SensorTemp` 0–7.

In `ElectraProtocol` byte 9, the source lists these low-to-high bit fields: `Clean` 2, `Power` 5.

In `ElectraProtocol` byte 11, the source lists these low-to-high bit fields: `LightToggle` 0–7.

In `ElectraProtocol` byte 12, the source lists these low-to-high bit fields: `Sum` 0–7.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRElectraAc` | `setRaw`, `on`, `off`, `setPower`, `setMode`, `setTemp`, `setFan`, `setSwingV`, `setSwingH`, `setLightToggle`, `setClean`, `setTurbo`, `setQuiet`, `setIFeel`, `setSensorUpdate`, `setSensorTemp` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `ElectraProtocol` | `SwingV` (3), `Temp` (5), `SwingH` (3), `SensorUpdate` (1), `Fan` (3), `Turbo` (1), `Quiet` (1), `IFeel` (1), `Mode` (3), `SensorTemp` (8), `Clean` (1), `Power` (1), `LightToggle` (8), `Sum` (8) |

| Native state constant | Value |
| --- | --- |
| `kElectraAcMinTemp` | 16 |
| `kElectraAcMaxTemp` | 32 |
| `kElectraAcTempDelta` | 8 |
| `kElectraAcSwingOn` | 0 |
| `kElectraAcSwingOff` | 7 |
| `kElectraAcFanAuto` | 5 |
| `kElectraAcFanLow` | 3 |
| `kElectraAcFanMed` | 2 |
| `kElectraAcFanHigh` | 1 |
| `kElectraAcAuto` | 0 |
| `kElectraAcCool` | 1 |
| `kElectraAcDry` | 2 |
| `kElectraAcHeat` | 4 |
| `kElectraAcFan` | 6 |
| `kElectraAcLightToggleOn` | 21 |
| `kElectraAcLightToggleMask` | 17 |
| `kElectraAcLightToggleOff` | 8 |
| `kElectraAcSensorTempDelta` | 74 |
| `kElectraAcSensorMinTemp` | 0 |
| `kElectraAcSensorMaxTemp` | 50 |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendElectraAC`.

- `sendElectraAC` passes 0 extra repeat(s) to the generic sender for this burst group.

State integrity is implemented by these helpers:

- `IRElectraAc::calcChecksum` uses `sumBytes` with result `state[0]`, `sumBytes(state, length - 1)`
- `IRElectraAc::validChecksum` uses `calcChecksum` with result `(state[length - 1] == calcChecksum(state, length))`
- `IRElectraAc::checksum` uses `calcChecksum` writes `_.Sum = calcChecksum(_.raw, length)`

## References

- [ir_Electra.cpp](../references/IRremoteESP8266/src/ir_Electra.cpp) (sendElectraAC, decodeElectraAC)
- [ir_Electra.h](../references/IRremoteESP8266/src/ir_Electra.h) (state fields, constants, and supported models)
- [ir_Electra_test.cpp](../references/IRremoteESP8266/test/ir_Electra_test.cpp) (waveform and state test cases)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
