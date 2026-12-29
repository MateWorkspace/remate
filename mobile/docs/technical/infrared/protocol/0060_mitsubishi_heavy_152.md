# Mitsubishi Heavy 152

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `MITSUBISHI_HEAVY_152`. The relevant implementation entry points are `IRsend::sendMitsubishiHeavy152`, `IRrecv::decodeMitsubishiHeavy`.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendMitsubishiHeavy88` | 3140 µs | 1630 µs | 370 µs | 420 µs | 370 µs | 1220 µs | 370 µs | 100000 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 152 bits.

- `sendMitsubishiHeavy88` sends `nbytes` payload bytes from `data`, LSB first within each byte, in buffer order.

In `Mitsubishi152Protocol` byte 5, the source lists these low-to-high bit fields: `Mode` 0–2, `Power` 3, `Clean` 5, `Filter` 6.

In `Mitsubishi152Protocol` byte 7, the source lists these low-to-high bit fields: `Temp` 0–3.

In `Mitsubishi152Protocol` byte 9, the source lists these low-to-high bit fields: `Fan` 0–3.

In `Mitsubishi152Protocol` byte 11, the source lists these low-to-high bit fields: `Three` 1, `D` 4, `SwingV` 5–7.

In `Mitsubishi152Protocol` byte 13, the source lists these low-to-high bit fields: `SwingH` 0–3.

In `Mitsubishi152Protocol` byte 15, the source lists these low-to-high bit fields: `Night` 6, `Silent` 7.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRMitsubishiHeavy152Ac` | `setRaw`, `on`, `off`, `setPower`, `setTemp`, `setFan`, `setMode`, `setSwingVertical`, `setSwingHorizontal`, `setNight`, `setSilent`, `setFilter`, `setClean`, `setTurbo`, `setEcono` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `Mitsubishi152Protocol` | `Mode` (3), `Power` (1), `Clean` (1), `Filter` (1), `Temp` (4), `Fan` (4), `Three` (1), `D` (1), `SwingV` (3), `SwingH` (4), `Night` (1), `Silent` (1) |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendMitsubishiHeavy152`.

The wrapper calls `IRsend::sendMitsubishiHeavy88` for nested encoding or transmission.

- `sendMitsubishiHeavy88` passes `repeat` extra repeat(s) to the generic sender for this burst group.

State integrity is implemented by these helpers:

- `IRMitsubishiHeavy152Ac::checksum` uses `invertBytePairs`
- `IRMitsubishiHeavy152Ac::validChecksum` uses `checkInvertedBytePairs` with result `checkInvertedBytePairs(state + kOffset, length - kOffset)`

## References

- [ir_MitsubishiHeavy.cpp](../references/IRremoteESP8266/src/ir_MitsubishiHeavy.cpp) (sendMitsubishiHeavy152, decodeMitsubishiHeavy, sendMitsubishiHeavy88)
- [ir_MitsubishiHeavy.h](../references/IRremoteESP8266/src/ir_MitsubishiHeavy.h) (state fields, constants, and supported models)
- [ir_MitsubishiHeavy_test.cpp](../references/IRremoteESP8266/test/ir_MitsubishiHeavy_test.cpp) (waveform and state test cases)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
