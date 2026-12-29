# Mitsubishi A/C

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `MITSUBISHI_AC`. The relevant implementation entry points are `IRsend::sendMitsubishiAC`, `IRrecv::decodeMitsubishiAC`.

The source identifies Mitsubishi Electric MLZ-RX5017AS A/C, Mitsubishi Electric SG153/M21EDF426 remote, Mitsubishi Electric MSZ-GV2519 A/C, Mitsubishi Electric RH151/M21ED6426 remote, Mitsubishi Electric MSZ-SF25VE3 A/C, Mitsubishi Electric SG15D remote, Mitsubishi Electric MSZ-ZW4017S A/C, Mitsubishi Electric MSZ-FHnnVE A/C, Mitsubishi Electric RH151 remote.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendMitsubishiAC` | 3400 µs | 1750 µs | 450 µs | 1300 µs | 450 µs | 420 µs | 440 µs | 15500 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 144 bits.

- `sendMitsubishiAC` sends `nbytes` payload bytes from `data`, LSB first within each byte, in buffer order.

In `Mitsubishi144Protocol` byte 5, the source lists these low-to-high bit fields: `Power` 5.

In `Mitsubishi144Protocol` byte 6, the source lists these low-to-high bit fields: `Mode` 3–5, `ISee` 6.

In `Mitsubishi144Protocol` byte 7, the source lists these low-to-high bit fields: `Temp` 0–3, `HalfDegree` 4.

In `Mitsubishi144Protocol` byte 8, the source lists these low-to-high bit fields: `WideVane` 4–7.

In `Mitsubishi144Protocol` byte 9, the source lists these low-to-high bit fields: `Fan` 0–2, `Vane` 3–5, `VaneBit` 6, `FanAuto` 7.

In `Mitsubishi144Protocol` byte 10, the source lists these low-to-high bit fields: `Clock` 0–7.

In `Mitsubishi144Protocol` byte 11, the source lists these low-to-high bit fields: `StopClock` 0–7.

In `Mitsubishi144Protocol` byte 12, the source lists these low-to-high bit fields: `StartClock` 0–7.

In `Mitsubishi144Protocol` byte 13, the source lists these low-to-high bit fields: `Timer` 0–2, `WeeklyTimer` 3.

In `Mitsubishi144Protocol` byte 14, the source lists these low-to-high bit fields: `Ecocool` 5.

In `Mitsubishi144Protocol` byte 15, the source lists these low-to-high bit fields: `DirectIndirect` 0–1, `AbsenseDetect` 2, `iSave10C` 5.

In `Mitsubishi144Protocol` byte 16, the source lists these low-to-high bit fields: `NaturalFlow` 1, `VaneLeft` 3–5.

In `Mitsubishi144Protocol` byte 17, the source lists these low-to-high bit fields: `Sum` 0–7.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRMitsubishiAC` | `setRaw`, `on`, `off`, `setPower`, `setTemp`, `setFan`, `setMode`, `setISave10C`, `setISee`, `setEcocool`, `setAbsenseDetect`, `setDirectIndirect`, `setNaturalFlow`, `setVane`, `setVaneLeft`, `setWideVane`, `setClock`, `setStartClock`, `setStopClock`, `setTimer`, `setWeeklyTimerEnabled` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `Mitsubishi144Protocol` | `Power` (1), `Mode` (3), `ISee` (1), `Temp` (4), `HalfDegree` (1), `WideVane` (4), `Fan` (3), `Vane` (3), `VaneBit` (1), `FanAuto` (1), `Clock` (8), `StopClock` (8), `StartClock` (8), `Timer` (3), `WeeklyTimer` (1), `Ecocool` (1), `DirectIndirect` (2), `AbsenseDetect` (1), `iSave10C` (1), `NaturalFlow` (1), `VaneLeft` (3), `Sum` (8) |

| Native state constant | Value |
| --- | --- |
| `kMitsubishiAcAuto` | 4 |
| `kMitsubishiAcCool` | 3 |
| `kMitsubishiAcDry` | 2 |
| `kMitsubishiAcHeat` | 1 |
| `kMitsubishiAcFan` | 7 |
| `kMitsubishiAcFanAuto` | 0 |
| `kMitsubishiAcFanMax` | 5 |
| `kMitsubishiAcFanRealMax` | 4 |
| `kMitsubishiAcFanSilent` | 6 |
| `kMitsubishiAcFanQuiet` | 6 |
| `kMitsubishiAcMinTemp` | 16.0 |
| `kMitsubishiAcMaxTemp` | 31.0 |
| `kMitsubishiAcVaneAuto` | 0 |
| `kMitsubishiAcVaneSwing` | 7 |
| `kMitsubishiAcVaneAutoMove` | 7 |
| `kMitsubishiAcWideVaneAuto` | 8 |
| `kMitsubishiAcNoTimer` | 0 |
| `kMitsubishiAcStartTimer` | 5 |
| `kMitsubishiAcStopTimer` | 3 |
| `kMitsubishiAcStartStopTimer` | 7 |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendMitsubishiAC`.

The generic dispatch enforces at least 1 additional repeat(s) for the integer-payload path when applicable. Individual senders can apply their own sequence.

- `sendMitsubishiAC` passes `repeat` extra repeat(s) to the generic sender for this burst group.

State integrity is implemented by these helpers:

- `IRMitsubishiAC::checksum` uses `calculateChecksum` writes `_.Sum = calculateChecksum(_.raw)`
- `IRMitsubishiAC::validChecksum` uses `calculateChecksum` with result `calculateChecksum(data) == data[kMitsubishiACStateLength - 1]`
- `IRMitsubishiAC::calculateChecksum` uses `sumBytes` with result `sumBytes(data, kMitsubishiACStateLength - 1)`

## References

- [ir_Mitsubishi.cpp](../references/IRremoteESP8266/src/ir_Mitsubishi.cpp) (sendMitsubishiAC, decodeMitsubishiAC)
- [ir_Mitsubishi.h](../references/IRremoteESP8266/src/ir_Mitsubishi.h) (state fields, constants, and supported models)
- [ir_Mitsubishi_test.cpp](../references/IRremoteESP8266/test/ir_Mitsubishi_test.cpp) (waveform and state test cases)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
