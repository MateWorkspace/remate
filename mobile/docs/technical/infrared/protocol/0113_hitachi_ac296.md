# Hitachi A/C 296

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `HITACHI_AC296`. The relevant implementation entry points are `IRsend::sendHitachiAc296`, `IRrecv::decodeHitachiAc296`.

The source identifies Hitachi RAR-3U3 remote, Hitachi RAS-70YHA3 A/C.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendHitachiAC` | 3300 µs | 1700 µs | 400 µs | 1250 µs | 400 µs | 500 µs | 400 µs | 100000 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 296 bits.

- `sendHitachiAC` sends `nbytes` payload bytes from `data`, `MSBfirst` within each byte, in buffer order.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRHitachiAc296` | `setInvertedStates`, `setPower`, `on`, `off`, `setMode`, `setTemp`, `setFan`, `setRaw` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `HitachiAC296Protocol` | `Temp` (5), `OffTimerLow` (8), `OffTimerHigh` (8), `OnTimerLow` (8), `OnTimerHigh` (4), `OffTimerActive` (1), `OnTimerActive` (1), `Mode` (4), `Fan` (3), `Power` (1), `TimerActive` (1), `Humidity` (4) |

| Native state constant | Value |
| --- | --- |
| `kHitachiAc296Cool` | 3 |
| `kHitachiAc296DryCool` | 4 |
| `kHitachiAc296Heat` | 6 |
| `kHitachiAc296Auto` | 7 |
| `kHitachiAc296AutoDehumidifying` | 9 |
| `kHitachiAc296QuickLaundry` | 10 |
| `kHitachiAc296FanSilent` | 1 |
| `kHitachiAc296FanLow` | 2 |
| `kHitachiAc296FanMedium` | 3 |
| `kHitachiAc296FanHigh` | 4 |
| `kHitachiAc296FanAuto` | 5 |
| `kHitachiAc296TempAuto` | 1 |
| `kHitachiAc296MinTemp` | 16 |
| `kHitachiAc296MaxTemp` | 31 |
| `kHitachiAc296PowerOn` | 1 |
| `kHitachiAc296PowerOff` | 0 |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendHitachiAc296`.

The wrapper calls `IRsend::sendHitachiAC` for nested encoding or transmission.

- `sendHitachiAC` passes `repeat` extra repeat(s) to the generic sender for this burst group.

Integrity field details are unverified unless identified in the frame layout or cited sender.

## References

- [ir_Hitachi.cpp](../references/IRremoteESP8266/src/ir_Hitachi.cpp) (sendHitachiAc296, decodeHitachiAc296, sendHitachiAC)
- [ir_Hitachi.h](../references/IRremoteESP8266/src/ir_Hitachi.h) (state fields, constants, and supported models)
- [ir_Hitachi_test.cpp](../references/IRremoteESP8266/test/ir_Hitachi_test.cpp) (waveform and state test cases)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
