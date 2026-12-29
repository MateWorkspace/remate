# Eurom

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `EUROM`. The relevant implementation entry points are `IRsend::sendEurom`, `IRrecv::decodeEurom`.

The source identifies Eurom Polar 16CH.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendEurom` | 3257 µs | 3187 µs | 454 µs | 1162 µs | 454 µs | 355 µs | 454 µs | 50058 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 96 bits.

- `sendEurom` sends `nbytes` payload bytes from `data`, MSB first within each byte, in buffer order.

In `EuromProtocol` byte 0, the source lists these low-to-high bit fields: `Sum1` 0–7.

In `EuromProtocol` byte 1, the source lists these low-to-high bit fields: `Sum2` 0–7.

In `EuromProtocol` byte 2, the source lists these low-to-high bit fields: `Mode_Celsius` 0–7.

In `EuromProtocol` byte 3, the source lists these low-to-high bit fields: `Power_Swing` 0–7.

In `EuromProtocol` byte 4, the source lists these low-to-high bit fields: `Fahrenheit` 0–7.

In `EuromProtocol` byte 5, the source lists these low-to-high bit fields: `Sleep_OnTimer` 0–7.

In `EuromProtocol` byte 6, the source lists these low-to-high bit fields: `Sum3` 0–7.

In `EuromProtocol` byte 7, the source lists these low-to-high bit fields: `OffTimer` 0–7.

In `EuromProtocol` byte 8, the source lists these low-to-high bit fields: `OffTimerEnabled` 0–7.

In `EuromProtocol` byte 9, the source lists these low-to-high bit fields: `Sum4` 0–7.

In `EuromProtocol` byte 10, the source lists these low-to-high bit fields: `Fan` 0–7.

In `EuromProtocol` byte 11, the source lists these low-to-high bit fields: `Checksum` 0–7.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IREuromAc` | `setRaw`, `on`, `off`, `setPower`, `setMode`, `setTemp`, `setFan`, `setSwing`, `setSleep`, `setOffTimer`, `setOnTimer` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `EuromProtocol` | `Sum1` (8), `Sum2` (8), `Mode_Celsius` (8), `Power_Swing` (8), `Fahrenheit` (8), `Sleep_OnTimer` (8), `Sum3` (8), `OffTimer` (8), `OffTimerEnabled` (8), `Sum4` (8), `Fan` (8), `Checksum` (8) |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendEurom`.

- `sendEurom` passes `repeat` extra repeat(s) to the generic sender for this burst group.

State integrity is implemented by these helpers:

- `IREuromAc::calcChecksum` uses `sumNibbles` with result `checksum`
- `IREuromAc::validChecksum` uses `calcChecksum` with result `state[length - 1] == IREuromAc::calcChecksum(state, length)`
- `IREuromAc::checksum` uses `calcChecksum` writes `_.Checksum = IREuromAc::calcChecksum(_.raw, kEuromStateLength)`

## References

- [ir_Eurom.cpp](../references/IRremoteESP8266/src/ir_Eurom.cpp) (sendEurom, decodeEurom)
- [ir_Eurom.h](../references/IRremoteESP8266/src/ir_Eurom.h) (state fields, constants, and supported models)
- [ir_Eurom_test.cpp](../references/IRremoteESP8266/test/ir_Eurom_test.cpp) (waveform and state test cases)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
