# Haier A/C Yrw 02

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `HAIER_AC_YRW02`. The relevant implementation entry points are `IRsend::sendHaierACYRW02`, `IRrecv::decodeHaierACYRW02`.

The source identifies Haier YR-W02 remote, Haier HSU-09HMC203 A/C.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendHaierAC` | 3000 µs | 4300 µs | 520 µs | 1650 µs | 520 µs | 650 µs | 520 µs | 150000 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

- `sendHaierAC` enables a carrier of 38000 Hz at 50% duty.
- `sendHaierAC` also emits protocol-specific pulses outside the generic burst calls: mark 3000 µs, space 3000 µs. Check the sender for loop and branch placement.

## Frame Layout

The library dispatcher reports a default message width of 112 bits.

- `sendHaierAC` sends `nbytes` payload bytes from `data`, MSB first within each byte, in buffer order.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRHaierACYRW02` | `setRaw` |

## Device State

| Native state constant | Value |
| --- | --- |
| `kHaierAcYrw02MinTempC` | 16 |
| `kHaierAcYrw02MaxTempC` | 30 |
| `kHaierAcYrw02MinTempF` | 60 |
| `kHaierAcYrw02MaxTempF` | 86 |
| `kHaierAcYrw02DefTempC` | 25 |
| `kHaierAcYrw02ModelA` | 166 |
| `kHaierAcYrw02ModelB` | 89 |
| `kHaierAcYrw02SwingVOff` | 0 |
| `kHaierAcYrw02SwingVTop` | 1 |
| `kHaierAcYrw02SwingVMiddle` | 2 |
| `kHaierAcYrw02SwingVBottom` | 3 |
| `kHaierAcYrw02SwingVDown` | 10 |
| `kHaierAcYrw02SwingVAuto` | 12 |
| `kHaierAcYrw02SwingHMiddle` | 0 |
| `kHaierAcYrw02SwingHLeftMax` | 3 |
| `kHaierAcYrw02SwingHLeft` | 4 |
| `kHaierAcYrw02SwingHRight` | 5 |
| `kHaierAcYrw02SwingHRightMax` | 6 |
| `kHaierAcYrw02SwingHAuto` | 7 |
| `kHaierAcYrw02FanHigh` | 1 |
| `kHaierAcYrw02FanMed` | 2 |
| `kHaierAcYrw02FanLow` | 3 |
| `kHaierAcYrw02FanAuto` | 5 |
| `kHaierAcYrw02Auto` | 0 |
| `kHaierAcYrw02Cool` | 1 |
| `kHaierAcYrw02Dry` | 2 |
| `kHaierAcYrw02Heat` | 4 |
| `kHaierAcYrw02Fan` | 6 |
| `kHaierAcYrw02ButtonTempUp` | 0 |
| `kHaierAcYrw02ButtonTempDown` | 1 |
| `kHaierAcYrw02ButtonSwingV` | 2 |
| `kHaierAcYrw02ButtonSwingH` | 3 |
| `kHaierAcYrw02ButtonFan` | 4 |
| `kHaierAcYrw02ButtonPower` | 5 |
| `kHaierAcYrw02ButtonMode` | 6 |
| `kHaierAcYrw02ButtonHealth` | 7 |
| `kHaierAcYrw02ButtonTurbo` | 8 |
| `kHaierAcYrw02ButtonSleep` | 11 |
| `kHaierAcYrw02ButtonTimer` | 16 |
| `kHaierAcYrw02ButtonLock` | 20 |
| `kHaierAcYrw02ButtonCFAB` | 26 |
| `kHaierAcYrw02NoTimers` | 0 |
| `kHaierAcYrw02OffTimer` | 1 |
| `kHaierAcYrw02OnTimer` | 2 |
| `kHaierAcYrw02OnThenOffTimer` | 4 |
| `kHaierAcYrw02OffThenOnTimer` | 5 |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendHaierACYRW02`.

The wrapper calls `IRsend::sendHaierAC` for nested encoding or transmission.

- `sendHaierAC` passes 0 extra repeat(s) to the generic sender for this burst group.

State integrity is implemented by these helpers:

- `IRHaierACYRW02::validChecksum` uses `validChecksum` with result `IRHaierAC176::validChecksum(state, length)`

## References

- [ir_Haier.cpp](../references/IRremoteESP8266/src/ir_Haier.cpp) (sendHaierACYRW02, decodeHaierACYRW02, sendHaierAC)
- [ir_Haier.h](../references/IRremoteESP8266/src/ir_Haier.h) (state fields, constants, and supported models)
- [ir_Haier_test.cpp](../references/IRremoteESP8266/test/ir_Haier_test.cpp) (waveform and state test cases)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
