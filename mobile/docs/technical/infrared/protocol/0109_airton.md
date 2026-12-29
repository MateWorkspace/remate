# Airton

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `AIRTON`. The relevant implementation entry points are `IRsend::sendAirton`, `IRrecv::decodeAirton`.

The source identifies Airton SMVH09B-2A2A3NH ref. 409730 A/C, Airton RD1A1 remote.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendAirton` | 6630 µs | 3350 µs | 400 µs | 1260 µs | 400 µs | 430 µs | 400 µs | 100000 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 56 bits.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| command | `0` |
| address | `0` |

- `sendAirton` sends `nbits` payload bits from `data`, LSB first.

In `AirtonProtocol` byte 2, the source lists these low-to-high bit fields: `Mode` 0–2, `Power` 3, `Fan` 4–6, `Turbo` 7.

In `AirtonProtocol` byte 3, the source lists these low-to-high bit fields: `Temp` 0–3.

In `AirtonProtocol` byte 4, the source lists these low-to-high bit fields: `SwingV` 0.

In `AirtonProtocol` byte 5, the source lists these low-to-high bit fields: `Econo` 0, `Sleep` 1, `NotAutoOn` 2, `HeatOn` 4, `Health` 6, `Light` 7.

In `AirtonProtocol` byte 6, the source lists these low-to-high bit fields: `Sum` 0–7.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRAirtonAc` | `setRaw`, `on`, `off`, `setPower`, `setMode`, `setTemp`, `setFan`, `setSwingV`, `setLight`, `setEcono`, `setTurbo`, `setSleep`, `setHealth` |

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeAirton, RealExample` | value `0x5E1400090C11D3`, address `0x0`, command `0x0` |
| `TestDecodeAirton, SyntheticExample` | value `0x5E1400090C11D3`, address `0x0`, command `0x0` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `AirtonProtocol` | `Header` (16), `Mode` (3), `Power` (1), `Fan` (3), `Turbo` (1), `Temp` (4), `SwingV` (1), `Econo` (1), `Sleep` (1), `NotAutoOn` (1), `HeatOn` (1), `Health` (1), `Light` (1), `Sum` (8) |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendAirton`.

- `sendAirton` passes `repeat` extra repeat(s) to the generic sender for this burst group.

State integrity is implemented by these helpers:

- `IRAirtonAc::calcChecksum` uses `sumBytes` with result `(uint8_t)(0x7F - sumBytes(state, 6)) ^ 0x2C`
- `IRAirtonAc::validChecksum` uses `calcChecksum` with result `p.Sum == IRAirtonAc::calcChecksum(state)`
- `IRAirtonAc::checksum` uses `calcChecksum` writes `_.Sum = IRAirtonAc::calcChecksum(_.raw)`

For test vectors and waveform expectations, see the test cases cited below.

## References

- [ir_Airton.cpp](../references/IRremoteESP8266/src/ir_Airton.cpp) (sendAirton, decodeAirton)
- [ir_Airton.h](../references/IRremoteESP8266/src/ir_Airton.h) (state fields, constants, and supported models)
- [ir_Airton_test.cpp](../references/IRremoteESP8266/test/ir_Airton_test.cpp) (TestDecodeAirton, RealExample, TestDecodeAirton, SyntheticExample)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
