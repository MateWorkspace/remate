# Hitachi A/C 1

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `HITACHI_AC1`. The relevant implementation entry points are `IRsend::sendHitachiAC1`.

The source identifies Hitachi LT0541-HTA remote , Hitachi Series VI A/C (Circa 2007), Hitachi KAZE-312KSDP A/C, Hitachi R-LT0541-HTA/Y.K.1.1-1 V2.3 remote.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendHitachiAC1` | 3400 µs | 3400 µs | 400 µs | 1250 µs | 400 µs | 500 µs | 400 µs | 100000 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 104 bits.

- `sendHitachiAC1` sends `nbytes` payload bytes from `data`, MSB first within each byte, in buffer order.

In `Hitachi1Protocol` byte 3, the source lists these low-to-high bit fields: `Model` 6–7.

In `Hitachi1Protocol` byte 5, the source lists these low-to-high bit fields: `Fan` 0–3, `Mode` 4–7.

In `Hitachi1Protocol` byte 6, the source lists these low-to-high bit fields: `Temp` 2–6.

In `Hitachi1Protocol` byte 7, the source lists these low-to-high bit fields: `OffTimerLow` 0–7.

In `Hitachi1Protocol` byte 8, the source lists these low-to-high bit fields: `OffTimerHigh` 0–7.

In `Hitachi1Protocol` byte 9, the source lists these low-to-high bit fields: `OnTimerLow` 0–7.

In `Hitachi1Protocol` byte 10, the source lists these low-to-high bit fields: `OnTimerHigh` 0–7.

In `Hitachi1Protocol` byte 11, the source lists these low-to-high bit fields: `SwingToggle` 0, `Sleep` 1–3, `PowerToggle` 4, `Power` 5, `SwingV` 6, `SwingH` 7.

In `Hitachi1Protocol` byte 12, the source lists these low-to-high bit fields: `Sum` 0–7.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRHitachiAc1` | `setRaw`, `setModel`, `setPower`, `setPowerToggle`, `on`, `off`, `setMode`, `setTemp`, `setFan`, `setSwingToggle`, `setSwingV`, `setSwingH`, `setSleep`, `setOnTimer`, `setOffTimer` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `Hitachi1Protocol` | `Model` (2), `Fan` (4), `Mode` (4), `Temp` (5), `OffTimerLow` (8), `OffTimerHigh` (8), `OnTimerLow` (8), `OnTimerHigh` (8), `SwingToggle` (1), `Sleep` (3), `PowerToggle` (1), `Power` (1), `SwingV` (1), `SwingH` (1), `Sum` (8) |

| Native state constant | Value |
| --- | --- |
| `kHitachiAc1Model_A` | 2 |
| `kHitachiAc1Model_B` | 1 |
| `kHitachiAc1Dry` | 2 |
| `kHitachiAc1Fan` | 4 |
| `kHitachiAc1Cool` | 6 |
| `kHitachiAc1Heat` | 9 |
| `kHitachiAc1Auto` | 14 |
| `kHitachiAc1FanAuto` | 1 |
| `kHitachiAc1FanHigh` | 2 |
| `kHitachiAc1FanMed` | 4 |
| `kHitachiAc1FanLow` | 8 |
| `kHitachiAc1TempSize` | 5 |
| `kHitachiAc1TempDelta` | 7 |
| `kHitachiAc1TempAuto` | 25 |
| `kHitachiAc1TimerSize` | 16 |
| `kHitachiAc1SleepOff` | 0 |
| `kHitachiAc1Sleep1` | 1 |
| `kHitachiAc1Sleep2` | 2 |
| `kHitachiAc1Sleep3` | 3 |
| `kHitachiAc1Sleep4` | 4 |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendHitachiAC1`.

- `sendHitachiAC1` passes `repeat` extra repeat(s) to the generic sender for this burst group.

State integrity is implemented by these helpers:

- `IRHitachiAc1::calcChecksum` uses `reverseBits` with result `reverseBits(sum, 8)`
- `IRHitachiAc1::checksum` uses `calcChecksum` writes `_.Sum = calcChecksum(_.raw, length)`
- `IRHitachiAc1::validChecksum` uses `calcChecksum` with result `(state[length - 1] == calcChecksum(state, length))`

## References

- [ir_Hitachi.cpp](../references/IRremoteESP8266/src/ir_Hitachi.cpp) (sendHitachiAC1)
- [ir_Hitachi.h](../references/IRremoteESP8266/src/ir_Hitachi.h) (state fields, constants, and supported models)
- [ir_Hitachi_test.cpp](../references/IRremoteESP8266/test/ir_Hitachi_test.cpp) (waveform and state test cases)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
