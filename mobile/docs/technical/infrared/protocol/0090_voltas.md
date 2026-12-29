# Voltas

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `VOLTAS`. The relevant implementation entry points are `IRsend::sendVoltas`, `IRrecv::decodeVoltas`.

The source identifies Voltas 122LZF 4011252 Window A/C.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendVoltas` | 0 µs | 0 µs | 1026 µs | 2553 µs | 1026 µs | 554 µs | 1026 µs | 100000 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 80 bits.

- `sendVoltas` sends `nbytes` payload bytes from `data`, MSB first within each byte, in buffer order.

In `VoltasProtocol` byte 0, the source lists these low-to-high bit fields: `SwingH` 0, `SwingHChange` 1–7.

In `VoltasProtocol` byte 1, the source lists these low-to-high bit fields: `Mode` 0–3, `FanSpeed` 5–7.

In `VoltasProtocol` byte 2, the source lists these low-to-high bit fields: `SwingV` 0–2, `Wifi` 3, `Turbo` 5, `Sleep` 6, `Power` 7.

In `VoltasProtocol` byte 3, the source lists these low-to-high bit fields: `Temp` 0–3, `Econo` 6, `TempSet` 7.

In `VoltasProtocol` byte 4, the source lists these low-to-high bit fields: `OnTimerMins` 0–5, `OnTimer12Hr` 7.

In `VoltasProtocol` byte 5, the source lists these low-to-high bit fields: `OffTimerMins` 0–5, `OffTimer12Hr` 7.

In `VoltasProtocol` byte 7, the source lists these low-to-high bit fields: `OnTimerHrs` 0–3, `OffTimerHrs` 4–7.

In `VoltasProtocol` byte 8, the source lists these low-to-high bit fields: `Light` 5, `OffTimerEnable` 6, `OnTimerEnable` 7.

In `VoltasProtocol` byte 9, the source lists these low-to-high bit fields: `Checksum` 0–7.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRVoltas` | `setModel`, `setRaw`, `on`, `off`, `setPower`, `setMode`, `setTemp`, `setFan`, `setSwingV`, `setSwingH`, `setSwingHChange`, `setWifi`, `setTurbo`, `setEcono`, `setLight`, `setSleep`, `setOnTime`, `setOffTime` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `VoltasProtocol` | `SwingH` (1), `SwingHChange` (7), `Mode` (4), `FanSpeed` (3), `SwingV` (3), `Wifi` (1), `Turbo` (1), `Sleep` (1), `Power` (1), `Temp` (4), `Econo` (1), `TempSet` (1), `OnTimerMins` (6), `OnTimer12Hr` (1), `OffTimerMins` (6), `OffTimer12Hr` (1), `OnTimerHrs` (4), `OffTimerHrs` (4), `Light` (1), `OffTimerEnable` (1), `OnTimerEnable` (1), `Checksum` (8) |

| Native state constant | Value |
| --- | --- |
| `kVoltasFan` | 1 |
| `kVoltasHeat` | 2 |
| `kVoltasDry` | 4 |
| `kVoltasCool` | 8 |
| `kVoltasMinTemp` | 16 |
| `kVoltasDryTemp` | 24 |
| `kVoltasMaxTemp` | 30 |
| `kVoltasFanHigh` | 1 |
| `kVoltasFanMed` | 2 |
| `kVoltasFanLow` | 4 |
| `kVoltasFanAuto` | 7 |
| `kVoltasSwingHChange` | 124 |
| `kVoltasSwingHNoChange` | 25 |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendVoltas`.

- `sendVoltas` passes `repeat` extra repeat(s) to the generic sender for this burst group.

State integrity is implemented by these helpers:

- `IRVoltas::checksum` uses `calcChecksum` writes `_.Checksum = calcChecksum(_.raw)`
- `IRVoltas::validChecksum` uses `calcChecksum` with result `state[length - 1] == calcChecksum(state, length)`
- `IRVoltas::calcChecksum` uses `sumBytes` with result `~result`

## References

- [ir_Voltas.cpp](../references/IRremoteESP8266/src/ir_Voltas.cpp) (sendVoltas, decodeVoltas)
- [ir_Voltas.h](../references/IRremoteESP8266/src/ir_Voltas.h) (state fields, constants, and supported models)
- [ir_Voltas_test.cpp](../references/IRremoteESP8266/test/ir_Voltas_test.cpp) (waveform and state test cases)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
