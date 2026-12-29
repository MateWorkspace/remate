# Mitsubishi 112

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `MITSUBISHI112`. The relevant implementation entry points are `IRsend::sendMitsubishi112`, `IRrecv::decodeMitsubishi112`.

The source identifies Mitsubishi Electric MSH-A24WV A/C, Mitsubishi Electric MUH-A24WV A/C, Mitsubishi Electric KPOA remote.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendMitsubishi112` | 3450 µs | 1696 µs | 450 µs | 1250 µs | 450 µs | 385 µs | 450 µs | 100000 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 112 bits.

- `sendMitsubishi112` sends `nbytes` payload bytes from `data`, LSB first within each byte, in buffer order.

In `Mitsubishi112Protocol` byte 5, the source lists these low-to-high bit fields: `Power` 2.

In `Mitsubishi112Protocol` byte 6, the source lists these low-to-high bit fields: `Mode` 0–2.

In `Mitsubishi112Protocol` byte 7, the source lists these low-to-high bit fields: `Temp` 0–3.

In `Mitsubishi112Protocol` byte 8, the source lists these low-to-high bit fields: `Fan` 0–2, `SwingV` 3–5.

In `Mitsubishi112Protocol` byte 12, the source lists these low-to-high bit fields: `SwingH` 2–5.

In `Mitsubishi112Protocol` byte 13, the source lists these low-to-high bit fields: `Sum` 0–7.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRMitsubishi112` | `setRaw`, `on`, `off`, `setPower`, `setTemp`, `setFan`, `setMode`, `setSwingV`, `setSwingH`, `setQuiet` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `Mitsubishi112Protocol` | `Power` (1), `Mode` (3), `Temp` (4), `Fan` (3), `SwingV` (3), `SwingH` (4), `Sum` (8) |

| Native state constant | Value |
| --- | --- |
| `kMitsubishi112Cool` | 3 |
| `kMitsubishi112Heat` | 1 |
| `kMitsubishi112Auto` | 7 |
| `kMitsubishi112Dry` | 2 |
| `kMitsubishi112MinTemp` | 16 |
| `kMitsubishi112MaxTemp` | 31 |
| `kMitsubishi112FanMin` | 2 |
| `kMitsubishi112FanLow` | 3 |
| `kMitsubishi112FanMed` | 5 |
| `kMitsubishi112FanMax` | 0 |
| `kMitsubishi112FanQuiet` | 2 |
| `kMitsubishi112SwingVLowest` | 5 |
| `kMitsubishi112SwingVLow` | 4 |
| `kMitsubishi112SwingVMiddle` | 3 |
| `kMitsubishi112SwingVHigh` | 2 |
| `kMitsubishi112SwingVHighest` | 1 |
| `kMitsubishi112SwingVAuto` | 7 |
| `kMitsubishi112SwingHLeftMax` | 1 |
| `kMitsubishi112SwingHLeft` | 2 |
| `kMitsubishi112SwingHMiddle` | 3 |
| `kMitsubishi112SwingHRight` | 4 |
| `kMitsubishi112SwingHRightMax` | 5 |
| `kMitsubishi112SwingHWide` | 8 |
| `kMitsubishi112SwingHAuto` | 12 |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendMitsubishi112`.

- `sendMitsubishi112` passes `repeat` extra repeat(s) to the generic sender for this burst group.

State integrity is implemented by these helpers:

- `IRMitsubishi112::checksum` uses `calcChecksum` writes `_.Sum = IRTcl112Ac::calcChecksum(_.raw, kMitsubishi112StateLength)`

## References

- [ir_Mitsubishi.cpp](../references/IRremoteESP8266/src/ir_Mitsubishi.cpp) (sendMitsubishi112, decodeMitsubishi112)
- [ir_Mitsubishi.h](../references/IRremoteESP8266/src/ir_Mitsubishi.h) (state fields, constants, and supported models)
- [ir_Mitsubishi_test.cpp](../references/IRremoteESP8266/test/ir_Mitsubishi_test.cpp) (waveform and state test cases)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
