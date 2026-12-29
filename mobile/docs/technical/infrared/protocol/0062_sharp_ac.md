# Sharp A/C

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `SHARP_AC`. The relevant implementation entry points are `IRsend::sendSharpAc`, `IRrecv::decodeSharpAc`.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendSharpAc` | 3800 µs | 1900 µs | 470 µs | 1400 µs | 470 µs | 500 µs | 470 µs | 100000 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 104 bits.

- `sendSharpAc` sends `nbytes` payload bytes from `data`, LSB first within each byte, in buffer order.

In `SharpProtocol` byte 4, the source lists these low-to-high bit fields: `Temp` 0–3, `Model` 4.

In `SharpProtocol` byte 5, the source lists these low-to-high bit fields: `PowerSpecial` 4–7.

In `SharpProtocol` byte 6, the source lists these low-to-high bit fields: `Mode` 0–1, `Clean` 3, `Fan` 4–6.

In `SharpProtocol` byte 7, the source lists these low-to-high bit fields: `TimerHours` 0–3, `TimerType` 6, `TimerEnabled` 7.

In `SharpProtocol` byte 8, the source lists these low-to-high bit fields: `Swing` 0–2.

In `SharpProtocol` byte 10, the source lists these low-to-high bit fields: `Special` 0–7.

In `SharpProtocol` byte 11, the source lists these low-to-high bit fields: `Ion` 2, `Model2` 4.

In `SharpProtocol` byte 12, the source lists these low-to-high bit fields: `Sum` 4–7.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRSharpAc` | `setRaw`, `setModel`, `setPowerSpecial`, `on`, `off`, `setPower`, `setSpecial`, `setTemp`, `setMode`, `setFan`, `setTurbo`, `setSwingV`, `setSwingToggle`, `setIon`, `setEconoToggle`, `setLightToggle`, `setTimer`, `setClean` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `SharpProtocol` | `Temp` (4), `Model` (1), `PowerSpecial` (4), `Mode` (2), `Clean` (1), `Fan` (3), `TimerHours` (4), `TimerType` (1), `TimerEnabled` (1), `Swing` (3), `Special` (8), `Ion` (1), `Model2` (1), `Sum` (4) |

| Native state constant | Value |
| --- | --- |
| `kSharpAcByteTemp` | 4 |
| `kSharpAcMinTemp` | 15 |
| `kSharpAcMaxTemp` | 30 |
| `kSharpAcPowerUnknown` | 0 |
| `kSharpAcPowerOnFromOff` | 1 |
| `kSharpAcPowerOff` | 2 |
| `kSharpAcPowerOn` | 3 |
| `kSharpAcPowerSetSpecialOn` | 6 |
| `kSharpAcPowerSetSpecialOff` | 7 |
| `kSharpAcPowerTimerSetting` | 8 |
| `kSharpAcAuto` | 0 |
| `kSharpAcFan` | 0 |
| `kSharpAcDry` | 3 |
| `kSharpAcCool` | 2 |
| `kSharpAcHeat` | 1 |
| `kSharpAcFanAuto` | 2 |
| `kSharpAcFanMin` | 4 |
| `kSharpAcFanMed` | 3 |
| `kSharpAcFanA705Low` | 3 |
| `kSharpAcFanHigh` | 5 |
| `kSharpAcFanA705Med` | 5 |
| `kSharpAcFanMax` | 7 |
| `kSharpAcTimerIncrement` | 30 |
| `kSharpAcTimerHoursOff` | 0 |
| `kSharpAcTimerHoursMax` | 12 |
| `kSharpAcOffTimerType` | 0 |
| `kSharpAcOnTimerType` | 1 |
| `kSharpAcSwingVIgnore` | 0 |
| `kSharpAcSwingVHigh` | 1 |
| `kSharpAcSwingVOff` | 2 |
| `kSharpAcSwingVMid` | 3 |
| `kSharpAcSwingVLow` | 4 |
| `kSharpAcSwingVLast` | 5 |
| `kSharpAcSwingVLowest` | 6 |
| `kSharpAcSwingVCoanda` | 6 |
| `kSharpAcSwingVToggle` | 7 |
| `kSharpAcSpecialPower` | 0 |
| `kSharpAcSpecialTurbo` | 1 |
| `kSharpAcSpecialTempEcono` | 4 |
| `kSharpAcSpecialFan` | 5 |
| `kSharpAcSpecialSwing` | 6 |
| `kSharpAcSpecialTimer` | 192 |
| `kSharpAcSpecialTimerHalfHour` | 222 |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendSharpAc`.

- `sendSharpAc` passes `repeat` extra repeat(s) to the generic sender for this burst group.

State integrity is implemented by these helpers:

- `IRSharpAc::calcChecksum` uses `xorBytes` with result `GETBITS8(xorsum, kLowNibble, kNibbleSize)`
- `IRSharpAc::validChecksum` uses `calcChecksum` with result `GETBITS8(state[length - 1], kHighNibble, kNibbleSize) == IRSharpAc::calcChecksum(state, length)`
- `IRSharpAc::checksum` uses `calcChecksum` writes `_.Sum = calcChecksum(_.raw)`

## References

- [ir_Sharp.cpp](../references/IRremoteESP8266/src/ir_Sharp.cpp) (sendSharpAc, decodeSharpAc)
- [ir_Sharp.h](../references/IRremoteESP8266/src/ir_Sharp.h) (state fields, constants, and supported models)
- [ir_Sharp_test.cpp](../references/IRremoteESP8266/test/ir_Sharp_test.cpp) (waveform and state test cases)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
