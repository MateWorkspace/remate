# Neoclima

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `NEOCLIMA`. The relevant implementation entry points are `IRsend::sendNeoclima`, `IRrecv::decodeNeoclima`.

The source identifies Neoclima NS-09AHTI A/C, Neoclima ZH/TY-01 remote, Soleus Air TTWM1-10-01 A/C, Soleus Air ZCF/TL-05 remote.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendNeoclima` | 6112 µs | 7391 µs | 537 µs | 1651 µs | 537 µs | 571 µs | 537 µs | 7391 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

- `sendNeoclima` enables a carrier of 38000 Hz at 50% duty.
- `sendNeoclima` also emits protocol-specific pulses outside the generic burst calls: mark 537 µs, space 100000 µs. Check the sender for loop and branch placement.

## Frame Layout

The library dispatcher reports a default message width of 96 bits.

- `sendNeoclima` sends `nbytes` payload bytes from `data`, LSB first within each byte, in buffer order.

In `NeoclimaProtocol` byte 1, the source lists these low-to-high bit fields: `CHeat` 1, `Ion` 2.

In `NeoclimaProtocol` byte 3, the source lists these low-to-high bit fields: `Light` 0, `Hold` 2, `Turbo` 3, `Econo` 4, `Eye` 6.

In `NeoclimaProtocol` byte 5, the source lists these low-to-high bit fields: `Button` 0–4, `Fresh` 7.

In `NeoclimaProtocol` byte 7, the source lists these low-to-high bit fields: `Sleep` 0, `Power` 1, `SwingV` 2–3, `SwingH` 4, `Fan` 5–6, `UseFah` 7.

In `NeoclimaProtocol` byte 8, the source lists these low-to-high bit fields: `Follow` 0–7.

In `NeoclimaProtocol` byte 9, the source lists these low-to-high bit fields: `Temp` 0–4, `Mode` 5–7.

In `NeoclimaProtocol` byte 11, the source lists these low-to-high bit fields: `Sum` 0–7.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRNeoclimaAc` | `setRaw`, `setButton`, `on`, `off`, `setPower`, `setMode`, `setTemp`, `setFan`, `setSleep`, `setSwingV`, `setSwingH`, `setTurbo`, `setEcono`, `setFresh`, `setHold`, `setIon`, `setLight`, `setEye` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `NeoclimaProtocol` | `CHeat` (1), `Ion` (1), `Light` (1), `Hold` (1), `Turbo` (1), `Econo` (1), `Eye` (1), `Button` (5), `Fresh` (1), `Sleep` (1), `Power` (1), `SwingV` (2), `SwingH` (1), `Fan` (2), `UseFah` (1), `Follow` (8), `Temp` (5), `Mode` (3), `Sum` (8) |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendNeoclima`.

- `sendNeoclima` passes 0 extra repeat(s) to the generic sender for this burst group.

State integrity is implemented by these helpers:

- `IRNeoclimaAc::calcChecksum` uses `sumBytes` with result `state[0]`, `sumBytes(state, length - 1)`
- `IRNeoclimaAc::validChecksum` uses `calcChecksum` with result `(state[length - 1] == calcChecksum(state, length))`
- `IRNeoclimaAc::checksum` uses `calcChecksum` writes `_.Sum = calcChecksum(_.raw, length)`

## References

- [ir_Neoclima.cpp](../references/IRremoteESP8266/src/ir_Neoclima.cpp) (sendNeoclima, decodeNeoclima)
- [ir_Neoclima.h](../references/IRremoteESP8266/src/ir_Neoclima.h) (state fields, constants, and supported models)
- [ir_Neoclima_test.cpp](../references/IRremoteESP8266/test/ir_Neoclima_test.cpp) (waveform and state test cases)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
