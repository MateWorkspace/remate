# Daikin

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `DAIKIN`. The relevant implementation entry points are `IRsend::sendDaikin`, `IRrecv::decodeDaikin`.

The source identifies Daikin ARC433** remote, Daikin M Series A/C, Daikin FTXM-M A/C, Daikin ARC466A12 remote, Daikin ARC466A33 remote, Daikin ARC443A5 remote.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendDaikin` | 0 µs | 0 µs | 428 µs | 1280 µs | 428 µs | 428 µs | 428 µs | 29428 µs | 38000 Hz | 50% |
| `sendDaikin` | 3650 µs | 1623 µs | 428 µs | 1280 µs | 428 µs | 428 µs | 428 µs | 29428 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 280 bits.

The normal 35-byte state is sent in three sections of 8, 8, and 19 bytes, preceded by a five-zero-bit transmission preamble. The 27-byte legacy input omits the first state section from the input buffer. The sender substitutes its fixed 64-bit first section before sending the remaining two sections.

- `sendDaikin` sends 5 payload bits from `static_cast<uint64_t>(0b00000)`, LSB first.
- `sendDaikin` sends 64 payload bits from `kDaikinFirstHeader64`, LSB first.
- `sendDaikin` sends 8 payload bytes from `data`, LSB first within each byte, in buffer order.
- `sendDaikin` sends 8 payload bytes from `data + offset`, LSB first within each byte, in buffer order.
- `sendDaikin` sends `nbytes - offset` payload bytes from `data + offset`, LSB first within each byte, in buffer order.

In `DaikinESPProtocol` byte 6, the source lists these low-to-high bit fields: `Comfort` 4.

In `DaikinESPProtocol` byte 7, the source lists these low-to-high bit fields: `Sum1` 0–7.

In `DaikinESPProtocol` byte 15, the source lists these low-to-high bit fields: `Sum2` 0–7.

In `DaikinESPProtocol` byte 21, the source lists these low-to-high bit fields: `Power` 0, `OnTimer` 1, `OffTimer` 2, `Mode` 4–6.

In `DaikinESPProtocol` byte 22, the source lists these low-to-high bit fields: `Temp` 0–7.

In `DaikinESPProtocol` byte 24, the source lists these low-to-high bit fields: `SwingV` 0–3, `Fan` 4–7.

In `DaikinESPProtocol` byte 25, the source lists these low-to-high bit fields: `SwingH` 0–3.

In `DaikinESPProtocol` byte 29, the source lists these low-to-high bit fields: `Powerful` 0, `Quiet` 5.

In `DaikinESPProtocol` byte 32, the source lists these low-to-high bit fields: `Sensor` 1, `Econo` 2, `WeeklyTimer` 7.

In `DaikinESPProtocol` byte 33, the source lists these low-to-high bit fields: `Mold` 1.

In `DaikinESPProtocol` byte 34, the source lists these low-to-high bit fields: `Sum3` 0–7.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRDaikinESP` | `setRaw`, `on`, `off`, `setPower`, `setTemp`, `setFan`, `setMode`, `setSwingVertical`, `setSwingHorizontal`, `setQuiet`, `setPowerful`, `setSensor`, `setEcono`, `setMold`, `setComfort`, `setCurrentTime`, `setCurrentDay`, `setWeeklyTimerEnable` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `DaikinESPProtocol` | `Comfort` (1), `Sum1` (8), `CurrentTime` (11), `CurrentDay` (3), `Sum2` (8), `Power` (1), `OnTimer` (1), `OffTimer` (1), `Mode` (3), `Temp` (8), `SwingV` (4), `Fan` (4), `SwingH` (4), `OnTime` (12), `OffTime` (12), `Powerful` (1), `Quiet` (1), `Sensor` (1), `Econo` (1), `WeeklyTimer` (1), `Mold` (1), `Sum3` (8) |

| Native state constant | Value |
| --- | --- |
| `kDaikinAuto` | 0 |
| `kDaikinDry` | 2 |
| `kDaikinCool` | 3 |
| `kDaikinHeat` | 4 |
| `kDaikinFan` | 6 |
| `kDaikinMinTemp` | 10 |
| `kDaikinMaxTemp` | 32 |
| `kDaikinFanMin` | 1 |
| `kDaikinFanMed` | 3 |
| `kDaikinFanMax` | 5 |
| `kDaikinFanAuto` | 10 |
| `kDaikinFanQuiet` | 11 |
| `kDaikinSwingOn` | 15 |
| `kDaikinSwingOff` | 0 |
| `kDaikinBeepQuiet` | 1 |
| `kDaikinLightBright` | 1 |
| `kDaikinLightDim` | 2 |
| `kDaikinLightOff` | 3 |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendDaikin`.

For a normal state, compute each section's final byte as the sum of the preceding bytes in that section, modulo 256. In the full buffer those checksum bytes are at indices 7, 15, and 34. Transmit the preamble and each section in order. A requested repeat replays the entire preamble and section sequence.

- `sendDaikin` passes 0 extra repeat(s) to the generic sender for this burst group.

State integrity is implemented by these helpers:

- `IRDaikinESP::validChecksum` uses `sumBytes`
- `IRDaikinESP::checksum` uses `sumBytes` writes `_.Sum1 = sumBytes(_.raw, kDaikinSection1Length - 1)`, `_.Sum2 = sumBytes(_.raw + kDaikinSection1Length, kDaikinSection2Length - 1)`, `_.Sum3 = sumBytes(_.raw + kDaikinSection1Length + kDaikinSection2Length, kDaikinSection3Length - 1)`

## References

- [ir_Daikin.cpp](../references/IRremoteESP8266/src/ir_Daikin.cpp) (sendDaikin, decodeDaikin)
- [ir_Daikin.h](../references/IRremoteESP8266/src/ir_Daikin.h) (state fields, constants, and supported models)
- [ir_Daikin_test.cpp](../references/IRremoteESP8266/test/ir_Daikin_test.cpp) (waveform and state test cases)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
