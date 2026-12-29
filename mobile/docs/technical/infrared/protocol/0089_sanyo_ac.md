# Sanyo A/C

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `SANYO_AC`. The relevant implementation entry points are `IRsend::sendSanyoAc`, `IRrecv::decodeSanyoAc`.

The source identifies Sanyo SAP-K121AHA A/C, Sanyo RCS-2HS4E remote, Sanyo SAP-K242AH A/C, Sanyo RCS-2S4E remote.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendSanyoAc` | 8500 µs | 4200 µs | 500 µs | 1600 µs | 500 µs | 550 µs | 500 µs | 100000 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 72 bits.

- `sendSanyoAc` sends `nbytes` payload bytes from `data`, LSB first within each byte, in buffer order.

In `SanyoProtocol` byte 1, the source lists these low-to-high bit fields: `Temp` 0–4.

In `SanyoProtocol` byte 2, the source lists these low-to-high bit fields: `SensorTemp` 0–4, `Sensor` 5, `Beep` 6.

In `SanyoProtocol` byte 3, the source lists these low-to-high bit fields: `OffHour` 0–3.

In `SanyoProtocol` byte 4, the source lists these low-to-high bit fields: `Fan` 0–1, `OffTimer` 2, `Mode` 4–6.

In `SanyoProtocol` byte 5, the source lists these low-to-high bit fields: `SwingV` 0–2, `Power` 6–7.

In `SanyoProtocol` byte 6, the source lists these low-to-high bit fields: `Sleep` 3.

In `SanyoProtocol` byte 8, the source lists these low-to-high bit fields: `Sum` 0–7.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRSanyoAc` | `setRaw`, `on`, `off`, `setPower`, `setMode`, `setTemp`, `setSensorTemp`, `setFan`, `setSwingV`, `setSleep`, `setSensor`, `setBeep`, `setOffTimer` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `SanyoProtocol` | `Temp` (5), `SensorTemp` (5), `Sensor` (1), `Beep` (1), `OffHour` (4), `Fan` (2), `OffTimer` (1), `Mode` (3), `SwingV` (3), `Power` (2), `Sleep` (1), `Sum` (8) |

| Native state constant | Value |
| --- | --- |
| `kSanyoAcTempMin` | 16 |
| `kSanyoAcTempMax` | 30 |
| `kSanyoAcTempDelta` | 4 |
| `kSanyoAcHeat` | 1 |
| `kSanyoAcCool` | 2 |
| `kSanyoAcDry` | 3 |
| `kSanyoAcAuto` | 4 |
| `kSanyoAcFanAuto` | 0 |
| `kSanyoAcFanHigh` | 1 |
| `kSanyoAcFanLow` | 2 |
| `kSanyoAcFanMedium` | 3 |
| `kSanyoAcPowerOff` | 1 |
| `kSanyoAcPowerOn` | 2 |
| `kSanyoAcSwingVAuto` | 0 |
| `kSanyoAcSwingVLowest` | 2 |
| `kSanyoAcSwingVLow` | 3 |
| `kSanyoAcSwingVLowerMiddle` | 4 |
| `kSanyoAcSwingVUpperMiddle` | 5 |
| `kSanyoAcSwingVHigh` | 6 |
| `kSanyoAcSwingVHighest` | 7 |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendSanyoAc`.

- `sendSanyoAc` passes `repeat` extra repeat(s) to the generic sender for this burst group.

State integrity is implemented by these helpers:

- `IRSanyoAc::calcChecksum` uses `sumNibbles` with result `length ? sumNibbles(state, length - 1) : 0`
- `IRSanyoAc::validChecksum` uses `calcChecksum` with result `length && state[length - 1] == IRSanyoAc::calcChecksum(state, length)`
- `IRSanyoAc::checksum` uses `calcChecksum` writes `_.Sum = calcChecksum(_.raw)`

## References

- [ir_Sanyo.cpp](../references/IRremoteESP8266/src/ir_Sanyo.cpp) (sendSanyoAc, decodeSanyoAc)
- [ir_Sanyo.h](../references/IRremoteESP8266/src/ir_Sanyo.h) (state fields, constants, and supported models)
- [ir_Sanyo_test.cpp](../references/IRremoteESP8266/test/ir_Sanyo_test.cpp) (waveform and state test cases)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
