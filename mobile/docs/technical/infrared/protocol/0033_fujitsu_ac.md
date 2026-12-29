# Fujitsu A/C

## Overview

**Statefulness:** Stateful. The normal settings frame and shorter dedicated action frames share the protocol.

The bundled IRremoteESP8266 library identifies this format as `FUJITSU_AC`. The relevant implementation entry points are `IRsend::sendFujitsuAC`, `IRrecv::decodeFujitsuAC`.

The source identifies Fujitsu AR-RAH2E remote (ARRAH2E), Fujitsu ASYG30LFCA A/C (ARRAH2E), Fujitsu General AR-RCE1E remote (ARRAH2E), Fujitsu General ASHG09LLCA A/C (ARRAH2E), Fujitsu General AOHG09LLC A/C (ARRAH2E), Fujitsu AR-DB1 remote (ARDB1), Fujitsu AST9RSGCW A/C (ARDB1), Fujitsu AR-REB1E remote (ARREB1E), Fujitsu ASYG7LMCA A/C (ARREB1E), Fujitsu AR-RAE1E remote (ARRAH2E), Fujitsu AGTV14LAC A/C (ARRAH2E), Fujitsu AR-RAC1E remote (ARRAH2E), Fujitsu ASTB09LBC A/C (ARRY4), Fujitsu AR-RY4 remote (ARRY4), Fujitsu General AR-JW2 remote (ARJW2), Fujitsu AR-DL10 remote (ARDB1), Fujitsu ASU30C1 A/C (ARDB1), Fujitsu AR-RAH1U remote (ARREB1E), Fujitsu AR-RAH2U remote (ARRAH2E), Fujitsu ASU12RLF A/C (ARREB1E), Fujitsu AR-REW4E remote (ARREW4E), Fujitsu ASYG09KETA-B A/C (ARREW4E), Fujitsu AR-REB4E remote (ARREB1E), Fujitsu ASTG09K A/C (ARREW4E), Fujitsu ASTG18K A/C (ARREW4E), Fujitsu AR-REW1E remote (ARREW4E), Fujitsu AR-REG1U remote (ARRAH2E), OGeneral AR-RCL1E remote (ARRAH2E), Fujitsu General AR-JW17 remote (ARDB1), Fujitsu General AR-JW19 remote (ARDB1).

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendFujitsuAC` | 3324 µs | 1574 µs | 448 µs | 1182 µs | 448 µs | 390 µs | 448 µs | 8100 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

- `sendFujitsuAC` sends `nbytes` payload bytes from `data`, LSB first within each byte, in buffer order.

In `FujitsuProtocol` byte 2, the source lists these low-to-high bit fields: `Id` 4–5.

In `FujitsuProtocol` byte 5, the source lists these low-to-high bit fields: `Cmd` 0–7.

In `FujitsuProtocol` byte 6, the source lists these low-to-high bit fields: `RestLength` 0–7.

In `FujitsuProtocol` byte 7, the source lists these low-to-high bit fields: `Protocol` 0–7.

In `FujitsuProtocol` byte 8, the source lists these low-to-high bit fields: `Power` 0, `Fahrenheit` 1, `Temp` 2–7.

In `FujitsuProtocol` byte 9, the source lists these low-to-high bit fields: `Mode` 0–2, `Clean` 3, `TimerType` 4–5.

In `FujitsuProtocol` byte 10, the source lists these low-to-high bit fields: `Fan` 0–2, `Swing` 4–5.

In `FujitsuProtocol` byte 14, the source lists these low-to-high bit fields: `Filter` 3, `unknown` 5, `OutsideQuiet` 7.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRFujitsuAC` | `setModel`, `setRaw`, `setCmd`, `setPower`, `off`, `on`, `setOutsideQuiet`, `setTemp`, `setFanSpeed`, `setMode`, `setSwing`, `setClean`, `setFilter`, `setTimerType`, `setOnTimer`, `setOffSleepTimer`, `setOffTimer`, `setSleepTimer`, `setId`, `setCelsius` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `FujitsuProtocol` | `Id` (2), `Cmd` (8), `RestLength` (8), `Protocol` (8), `Power` (1), `Fahrenheit` (1), `Temp` (6), `Mode` (3), `Clean` (1), `TimerType` (2), `Fan` (3), `Swing` (2), `OffTimer` (11), `OffTimerEnable` (1), `OnTimer` (11), `OnTimerEnable` (1), `Filter` (1), `unknown` (1), `OutsideQuiet` (1) |

| Native state constant | Value |
| --- | --- |
| `kFujitsuAcModeAuto` | 0 |
| `kFujitsuAcModeCool` | 1 |
| `kFujitsuAcModeDry` | 2 |
| `kFujitsuAcModeFan` | 3 |
| `kFujitsuAcModeHeat` | 4 |
| `kFujitsuAcCmdStayOn` | 0 |
| `kFujitsuAcCmdTurnOn` | 1 |
| `kFujitsuAcCmdTurnOff` | 2 |
| `kFujitsuAcCmdEcono` | 9 |
| `kFujitsuAcCmdPowerful` | 57 |
| `kFujitsuAcCmdStepVert` | 108 |
| `kFujitsuAcCmdToggleSwingVert` | 109 |
| `kFujitsuAcCmdStepHoriz` | 121 |
| `kFujitsuAcCmdToggleSwingHoriz` | 122 |
| `kFujitsuAcFanAuto` | 0 |
| `kFujitsuAcFanHigh` | 1 |
| `kFujitsuAcFanMed` | 2 |
| `kFujitsuAcFanLow` | 3 |
| `kFujitsuAcFanQuiet` | 4 |
| `kFujitsuAcMinHeat` | 10 |
| `kFujitsuAcMinTemp` | 16 |
| `kFujitsuAcMaxTemp` | 30 |
| `kFujitsuAcTempOffsetC` | 16 |
| `kFujitsuAcMinHeatF` | 50 |
| `kFujitsuAcMinTempF` | 60 |
| `kFujitsuAcMaxTempF` | 88 |
| `kFujitsuAcTempOffsetF` | 44 |
| `kFujitsuAcSwingOff` | 0 |
| `kFujitsuAcSwingVert` | 1 |
| `kFujitsuAcSwingHoriz` | 2 |
| `kFujitsuAcSwingBoth` | 3 |
| `kFujitsuAcStopTimers` | 0 |
| `kFujitsuAcSleepTimer` | 1 |
| `kFujitsuAcOffTimer` | 2 |
| `kFujitsuAcOnTimer` | 3 |
| `kFujitsuAcTimerMax` | 720 |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendFujitsuAC`.

- `sendFujitsuAC` passes `repeat` extra repeat(s) to the generic sender for this burst group.

State integrity is implemented by these helpers:

- `IRFujitsuAC::checkSum` uses `sumBytes` writes `_.RestLength = _state_length - 7`, `_.Protocol = (_model == fujitsu_ac_remote_model_t::ARREW4E) ? 0x31 : 0x30`, `_.Power = (_cmd == kFujitsuAcCmdTurnOn) \|\| get10CHeat()`, `_.OutsideQuiet = 0`, `_.TimerType = kFujitsuAcStopTimers`, `_.Clean = false`, `_.Filter = false`, `_.OffTimer = getOffSleepTimer()`, `_.OnTimer = getOnTimer()`, `_.OffTimerEnable = _.OffTimer > 0`, `_.OnTimerEnable = _.OnTimer > 0`, `_.Swing = kFujitsuAcSwingOff`, `_.unknown = 1`, `_.longcode[_state_length - 1] = checksum_complement - checksum`, `_.shortcode[i] = _.longcode[i]`, `_.shortcode[_state_length_short - 1] = ~_.shortcode[_state_length_short - 2]`
- `IRFujitsuAC::validChecksum` uses `sumBytes` with result `state[length - 1] == (uint8_t)~state[length - 2]`, `checksum == (uint8_t)(sum_complement - sum)`

## References

- [ir_Fujitsu.cpp](../references/IRremoteESP8266/src/ir_Fujitsu.cpp) (sendFujitsuAC, decodeFujitsuAC)
- [ir_Fujitsu.h](../references/IRremoteESP8266/src/ir_Fujitsu.h) (state fields, constants, and supported models)
- [ir_Fujitsu_test.cpp](../references/IRremoteESP8266/test/ir_Fujitsu_test.cpp) (waveform and state test cases)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
