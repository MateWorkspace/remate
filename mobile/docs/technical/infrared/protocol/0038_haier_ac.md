# Haier A/C

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `HAIER_AC`. The relevant implementation entry points are `IRsend::sendHaierAC`, `IRrecv::decodeHaierAC`.

The source identifies Haier HSU07-HEA03 remote.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendHaierAC` | 3000 µs | 4300 µs | 520 µs | 1650 µs | 520 µs | 650 µs | 520 µs | 150000 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

- `sendHaierAC` enables a carrier of 38000 Hz at 50% duty.
- `sendHaierAC` also emits protocol-specific pulses outside the generic burst calls: mark 3000 µs, space 3000 µs. Check the sender for loop and branch placement.

## Frame Layout

The library dispatcher reports a default message width of 72 bits.

- `sendHaierAC` sends `nbytes` payload bytes from `data`, MSB first within each byte, in buffer order.

In `HaierProtocol` byte 1, the source lists these low-to-high bit fields: `Command` 0–3, `Temp` 4–7.

In `HaierProtocol` byte 2, the source lists these low-to-high bit fields: `CurrHours` 0–4, `unknown` 5, `SwingV` 6–7.

In `HaierProtocol` byte 3, the source lists these low-to-high bit fields: `CurrMins` 0–5, `OffTimer` 6, `OnTimer` 7.

In `HaierProtocol` byte 4, the source lists these low-to-high bit fields: `OffHours` 0–4, `Health` 5.

In `HaierProtocol` byte 5, the source lists these low-to-high bit fields: `OffMins` 0–5, `Fan` 6–7.

In `HaierProtocol` byte 6, the source lists these low-to-high bit fields: `OnHours` 0–4, `Mode` 5–7.

In `HaierProtocol` byte 7, the source lists these low-to-high bit fields: `OnMins` 0–5, `Sleep` 6.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRHaierAC` | `setRaw`, `setCommand`, `setFan`, `setMode`, `setTemp`, `setHealth`, `setSleep`, `setOnTimer`, `setOffTimer`, `setCurrTime`, `setSwingV` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `HaierProtocol` | `Command` (4), `Temp` (4), `CurrHours` (5), `unknown` (1), `SwingV` (2), `CurrMins` (6), `OffTimer` (1), `OnTimer` (1), `OffHours` (5), `Health` (1), `OffMins` (6), `Fan` (2), `OnHours` (5), `Mode` (3), `OnMins` (6), `Sleep` (1) |

| Native state constant | Value |
| --- | --- |
| `kHaierAcMinTemp` | 16 |
| `kHaierAcDefTemp` | 25 |
| `kHaierAcMaxTemp` | 30 |
| `kHaierAcCmdOff` | 0 |
| `kHaierAcCmdOn` | 1 |
| `kHaierAcCmdMode` | 2 |
| `kHaierAcCmdFan` | 3 |
| `kHaierAcCmdTempUp` | 6 |
| `kHaierAcCmdTempDown` | 7 |
| `kHaierAcCmdSleep` | 8 |
| `kHaierAcCmdTimerSet` | 9 |
| `kHaierAcCmdTimerCancel` | 10 |
| `kHaierAcCmdHealth` | 12 |
| `kHaierAcCmdSwing` | 13 |
| `kHaierAcSwingVOff` | 0 |
| `kHaierAcSwingVUp` | 1 |
| `kHaierAcSwingVDown` | 2 |
| `kHaierAcSwingVChg` | 3 |
| `kHaierAcAuto` | 0 |
| `kHaierAcCool` | 1 |
| `kHaierAcDry` | 2 |
| `kHaierAcHeat` | 3 |
| `kHaierAcFan` | 4 |
| `kHaierAcFanAuto` | 0 |
| `kHaierAcFanLow` | 1 |
| `kHaierAcFanMed` | 2 |
| `kHaierAcFanHigh` | 3 |
| `kHaierAcSleepBit` | 64 |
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

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendHaierAC`.

- `sendHaierAC` passes 0 extra repeat(s) to the generic sender for this burst group.

State integrity is implemented by these helpers:

- `IRHaierAC::checksum` uses `sumBytes` writes `_.Sum = sumBytes(_.remote_state, kHaierACStateLength - 1)`
- `IRHaierAC::validChecksum` uses `sumBytes` with result `(state[length - 1] == sumBytes(state, length - 1))`

## References

- [ir_Haier.cpp](../references/IRremoteESP8266/src/ir_Haier.cpp) (sendHaierAC, decodeHaierAC)
- [ir_Haier.h](../references/IRremoteESP8266/src/ir_Haier.h) (state fields, constants, and supported models)
- [ir_Haier_test.cpp](../references/IRremoteESP8266/test/ir_Haier_test.cpp) (waveform and state test cases)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
