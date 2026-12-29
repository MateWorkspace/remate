# Trotec

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `TROTEC`. The relevant implementation entry points are `IRsend::sendTrotec`, `IRrecv::decodeTrotec`.

The source identifies Trotec PAC 3200 A/C, Duux Blizzard Smart 10K / DXMA04 A/C.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendTrotec` | 5952 µs | 7364 µs | 592 µs | 1560 µs | 592 µs | 592 µs | 592 µs | 6184 µs | 36000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

- `sendTrotec` enables a carrier of 36000 Hz at 50% duty.
- `sendTrotec` also emits protocol-specific pulses outside the generic burst calls: mark 592 µs, space 1500 µs. Check the sender for loop and branch placement.

## Frame Layout

The library dispatcher reports a default message width of 72 bits.

- `sendTrotec` sends `nbytes` payload bytes from `data`, LSB first within each byte, in buffer order.

In `TrotecProtocol` byte 0, the source lists these low-to-high bit fields: `Intro1` 0–7.

In `TrotecProtocol` byte 1, the source lists these low-to-high bit fields: `Intro2` 0–7.

In `TrotecProtocol` byte 2, the source lists these low-to-high bit fields: `Mode` 0–1, `Power` 3, `Fan` 4–5.

In `TrotecProtocol` byte 3, the source lists these low-to-high bit fields: `Temp` 0–3, `Sleep` 7.

In `TrotecProtocol` byte 5, the source lists these low-to-high bit fields: `Timer` 6.

In `TrotecProtocol` byte 6, the source lists these low-to-high bit fields: `Hours` 0–7.

In `TrotecProtocol` byte 8, the source lists these low-to-high bit fields: `Sum` 0–7.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRTrotecESP` | `setRaw`, `on`, `off`, `setPower`, `setSpeed`, `setMode`, `setTemp`, `setSleep`, `setTimer` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `TrotecProtocol` | `Intro1` (8), `Intro2` (8), `Mode` (2), `Power` (1), `Fan` (2), `Temp` (4), `Sleep` (1), `Timer` (1), `Hours` (8), `Sum` (8) |

| Native state constant | Value |
| --- | --- |
| `kTrotecAuto` | 0 |
| `kTrotecCool` | 1 |
| `kTrotecDry` | 2 |
| `kTrotecFan` | 3 |
| `kTrotecFanLow` | 1 |
| `kTrotecFanMed` | 2 |
| `kTrotecFanHigh` | 3 |
| `kTrotecMinTemp` | 18 |
| `kTrotecDefTemp` | 25 |
| `kTrotecMaxTemp` | 32 |
| `kTrotecMaxTimer` | 23 |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendTrotec`.

- `sendTrotec` passes 0 extra repeat(s) to the generic sender for this burst group.

State integrity is implemented by these helpers:

- `IRTrotecESP::calcChecksum` uses `sumBytes` with result `sumBytes(state + 2, length - 3)`
- `IRTrotecESP::validChecksum` uses `calcChecksum` with result `state[length - 1] == calcChecksum(state, length)`
- `IRTrotecESP::checksum` uses `sumBytes` writes `_.Sum = sumBytes(_.raw + 2, kTrotecStateLength - 3)`

## References

- [ir_Trotec.cpp](../references/IRremoteESP8266/src/ir_Trotec.cpp) (sendTrotec, decodeTrotec)
- [ir_Trotec.h](../references/IRremoteESP8266/src/ir_Trotec.h) (state fields, constants, and supported models)
- [ir_Trotec_test.cpp](../references/IRremoteESP8266/test/ir_Trotec_test.cpp) (waveform and state test cases)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
