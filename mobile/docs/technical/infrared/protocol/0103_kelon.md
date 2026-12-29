# Kelon

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `KELON`. The relevant implementation entry points are `IRsend::sendKelon`, `IRrecv::decodeKelon`.

The source identifies Kelon ON/OFF 9000-12000.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendKelon` | 9000 µs | 4600 µs | 560 µs | 1680 µs | 560 µs | 600 µs | 560 µs | 200000 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 48 bits.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| address | `0` |
| command | `0` |

- `sendKelon` sends `nbits` payload bits from `data`, LSB first.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRKelonAc` | `setTogglePower`, `setTemp`, `setFan`, `setDryGrade`, `setMode`, `setToggleSwingVertical`, `setSleep`, `setSupercool`, `setTimer`, `setTimerEnabled`, `setRaw` |

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeKelon, Timer12HSmartMode` | value `0x1679030683` |
| `TestDecodeKelon, Timer5_5hSuperCoolMode` | value `0x100B0A010683` |
| `TestDecodeKelon, ChangeSettingsWithTimerSetHeatMode` | value `0x58000683` |
| `TestDecodeKelon, TestPowerToggleDryMode` | value `0x83040683` |
| `TestDecodeKelon, TestSwingToggleDryMode` | value `0x83800683` |
| `TestDecodeKelon, TestDryGradeNegativeValue` | value `0x83600683` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `KelonProtocol` | `Fan` (2), `PowerToggle` (1), `SleepEnabled` (1), `DehumidifierGrade` (3), `SwingVToggle` (1), `Mode` (3), `TimerEnabled` (1), `Temperature` (4), `TimerHalfHour` (1), `TimerHours` (6), `SmartModeEnabled` (1), `pad1` (4), `SuperCoolEnabled1` (1), `pad2` (2), `SuperCoolEnabled2` (1) |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendKelon`.

- `sendKelon` passes `repeat` extra repeat(s) to the generic sender for this burst group.

Integrity field details are unverified unless identified in the frame layout or cited sender.

For test vectors and waveform expectations, see the test cases cited below.

## References

- [ir_Kelon.cpp](../references/IRremoteESP8266/src/ir_Kelon.cpp) (sendKelon, decodeKelon)
- [ir_Kelon.h](../references/IRremoteESP8266/src/ir_Kelon.h) (state fields, constants, and supported models)
- [ir_Kelon_test.cpp](../references/IRremoteESP8266/test/ir_Kelon_test.cpp) (TestDecodeKelon, Timer12HSmartMode, TestDecodeKelon, Timer5_5hSuperCoolMode, TestDecodeKelon, ChangeSettingsWithTimerSetHeatMode, TestDecodeKelon, TestPowerToggleDryMode, TestDecodeKelon, TestSwingToggleDryMode, TestDecodeKelon, TestDryGradeNegativeValue)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
