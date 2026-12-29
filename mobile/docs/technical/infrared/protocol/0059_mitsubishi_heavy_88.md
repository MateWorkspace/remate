# Mitsubishi Heavy 88

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `MITSUBISHI_HEAVY_88`. The relevant implementation entry points are `IRsend::sendMitsubishiHeavy88`, `IRrecv::decodeMitsubishiHeavy`.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendMitsubishiHeavy88` | 3140 µs | 1630 µs | 370 µs | 420 µs | 370 µs | 1220 µs | 370 µs | 100000 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 88 bits.

- `sendMitsubishiHeavy88` sends `nbytes` payload bytes from `data`, LSB first within each byte, in buffer order.

In `Mitsubishi88Protocol` byte 5, the source lists these low-to-high bit fields: `SwingV5` 1, `SwingH1` 2–3, `Clean` 5, `SwingH2` 6–7.

In `Mitsubishi88Protocol` byte 7, the source lists these low-to-high bit fields: `SwingV7` 3–4, `Fan` 5–7.

In `Mitsubishi88Protocol` byte 9, the source lists these low-to-high bit fields: `Mode` 0–2, `Power` 3, `Temp` 4–7.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRMitsubishiHeavy88Ac` | `setRaw`, `on`, `off`, `setPower`, `setTemp`, `setFan`, `setMode`, `setSwingVertical`, `setSwingHorizontal`, `setTurbo`, `setEcono`, `setClean` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `Mitsubishi88Protocol` | `SwingV5` (1), `SwingH1` (2), `Clean` (1), `SwingH2` (2), `SwingV7` (2), `Fan` (3), `Mode` (3), `Power` (1), `Temp` (4) |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendMitsubishiHeavy88`.

- `sendMitsubishiHeavy88` passes `repeat` extra repeat(s) to the generic sender for this burst group.

State integrity is implemented by these helpers:

- `IRMitsubishiHeavy88Ac::checksum` uses `invertBytePairs`
- `IRMitsubishiHeavy88Ac::validChecksum` uses `validChecksum` with result `IRMitsubishiHeavy152Ac::validChecksum(state, length)`

## References

- [ir_MitsubishiHeavy.cpp](../references/IRremoteESP8266/src/ir_MitsubishiHeavy.cpp) (sendMitsubishiHeavy88, decodeMitsubishiHeavy)
- [ir_MitsubishiHeavy.h](../references/IRremoteESP8266/src/ir_MitsubishiHeavy.h) (state fields, constants, and supported models)
- [ir_MitsubishiHeavy_test.cpp](../references/IRremoteESP8266/test/ir_MitsubishiHeavy_test.cpp) (waveform and state test cases)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
