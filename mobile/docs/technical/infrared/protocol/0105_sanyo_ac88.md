# Sanyo A/C 88

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `SANYO_AC88`. The relevant implementation entry points are `IRsend::sendSanyoAc88`, `IRrecv::decodeSanyoAc88`.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendSanyoAc88` | 5400 µs | 2000 µs | 500 µs | 1500 µs | 500 µs | 750 µs | 500 µs | 3675 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

- `sendSanyoAc88` also emits protocol-specific pulses outside the generic burst calls: space 100000 µs. Check the sender for loop and branch placement.

## Frame Layout

The library dispatcher reports a default message width of 88 bits.

- `sendSanyoAc88` sends `nbytes` payload bytes from `data`, LSB first within each byte, in buffer order.

In `SanyoAc88Protocol` byte 2, the source lists these low-to-high bit fields: `Fan` 0–1, `Mode` 4–6, `Power` 7.

In `SanyoAc88Protocol` byte 3, the source lists these low-to-high bit fields: `Temp` 0–4, `Filter` 5, `SwingV` 6.

In `SanyoAc88Protocol` byte 4, the source lists these low-to-high bit fields: `ClockSecs` 0–7.

In `SanyoAc88Protocol` byte 5, the source lists these low-to-high bit fields: `ClockMins` 0–7.

In `SanyoAc88Protocol` byte 6, the source lists these low-to-high bit fields: `ClockHrs` 0–7.

In `SanyoAc88Protocol` byte 10, the source lists these low-to-high bit fields: `Turbo` 3, `EnableStartTimer` 4, `EnableStopTimer` 5, `Sleep` 6.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRSanyoAc88` | `setRaw`, `on`, `off`, `setPower`, `setMode`, `setTemp`, `setFan`, `setClock`, `setSwingV`, `setTurbo`, `setFilter`, `setSleep` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `SanyoAc88Protocol` | `Fan` (2), `Mode` (3), `Power` (1), `Temp` (5), `Filter` (1), `SwingV` (1), `ClockSecs` (8), `ClockMins` (8), `ClockHrs` (8), `Turbo` (1), `EnableStartTimer` (1), `EnableStopTimer` (1), `Sleep` (1) |

| Native state constant | Value |
| --- | --- |
| `kSanyoAc88Auto` | 0 |
| `kSanyoAc88FeelCool` | 1 |
| `kSanyoAc88Cool` | 2 |
| `kSanyoAc88FeelHeat` | 3 |
| `kSanyoAc88Heat` | 4 |
| `kSanyoAc88Fan` | 5 |
| `kSanyoAc88TempMin` | 10 |
| `kSanyoAc88TempMax` | 30 |
| `kSanyoAc88FanAuto` | 0 |
| `kSanyoAc88FanLow` | 1 |
| `kSanyoAc88FanMedium` | 2 |
| `kSanyoAc88FanHigh` | 3 |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendSanyoAc88`.

The generic dispatch enforces at least 2 additional repeat(s) for the integer-payload path when applicable. Individual senders can apply their own sequence.

- `sendSanyoAc88` passes `repeat` extra repeat(s) to the generic sender for this burst group.

Integrity field details are unverified unless identified in the frame layout or cited sender.

## References

- [ir_Sanyo.cpp](../references/IRremoteESP8266/src/ir_Sanyo.cpp) (sendSanyoAc88, decodeSanyoAc88)
- [ir_Sanyo.h](../references/IRremoteESP8266/src/ir_Sanyo.h) (state fields, constants, and supported models)
- [ir_Sanyo_test.cpp](../references/IRremoteESP8266/test/ir_Sanyo_test.cpp) (waveform and state test cases)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
