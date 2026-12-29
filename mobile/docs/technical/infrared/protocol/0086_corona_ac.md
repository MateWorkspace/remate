# Corona A/C

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `CORONA_AC`. The relevant implementation entry points are `IRsend::sendCoronaAc`, `IRrecv::decodeCoronaAc`.

The source identifies Corona CSH-N2211 A/C, Corona CSH-N2511 A/C, Corona CSH-N2811 A/C, Corona CSH-N4011 A/C, Corona AR-01 remote.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendCoronaAc` | 3500 µs | 1680 µs | 450 µs | 1270 µs | 450 µs | 420 µs | 450 µs | 10800 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 168 bits.

A 168-bit message comprises three seven-byte sections for settings, the on timer, and the off timer. The sender also accepts a seven-byte short message. A section holds the fixed bytes `0x28 0x61`, a section label, a data byte and its complement, then a second data byte and its complement.

- `sendCoronaAc` sends 7 payload bytes from `data + pos`, LSB first within each byte, in buffer order.

In `CoronaProtocol` byte 3, the source lists these low-to-high bit fields: `Fan` 0–1, `Econo` 3, `SwingVToggle` 6.

In `CoronaProtocol` byte 5, the source lists these low-to-high bit fields: `Temp` 0–3, `Power` 4, `PowerButton` 5, `Mode` 6–7.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRCoronaAc` | `setRaw`, `setTemp`, `setPower`, `setPowerButton`, `on`, `off`, `setMode`, `setFan`, `setEcono`, `setSwingVToggle`, `setOnTimer`, `setOffTimer` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `CoronaProtocol` | `Fan` (2), `Econo` (1), `SwingVToggle` (1), `Temp` (4), `Power` (1), `PowerButton` (1), `Mode` (2) |

| Native state constant | Value |
| --- | --- |
| `kCoronaAcFanAuto` | 0 |
| `kCoronaAcFanLow` | 1 |
| `kCoronaAcFanMedium` | 2 |
| `kCoronaAcFanHigh` | 3 |
| `kCoronaAcMinTemp` | 17 |
| `kCoronaAcMaxTemp` | 30 |
| `kCoronaAcModeHeat` | 0 |
| `kCoronaAcModeDry` | 1 |
| `kCoronaAcModeCool` | 2 |
| `kCoronaAcModeFan` | 3 |
| `kCoronaAcOnTimerSection` | 1 |
| `kCoronaAcOffTimerSection` | 2 |
| `kCoronaAcTimerMax` | 720 |
| `kCoronaAcTimerOff` | 65535 |
| `kCoronaAcTimerUnitsPerMin` | 30 |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendCoronaAc`.

Fill each transmitted section's fixed header and label, then write the bitwise complement of each data byte immediately after that byte. Emit whole sections in buffer order. Requested repeats replay the full sequence. The source provides a worked 21-byte example and identifies the special Auto/Max button format as unsupported.

- `sendCoronaAc` passes 0 extra repeat(s) to the generic sender for this burst group.

State integrity is implemented by these helpers:

- `IRCoronaAc::validSection`
- `IRCoronaAc::checksum`

## References

- [ir_Corona.cpp](../references/IRremoteESP8266/src/ir_Corona.cpp) (sendCoronaAc, decodeCoronaAc)
- [ir_Corona.h](../references/IRremoteESP8266/src/ir_Corona.h) (state fields, constants, and supported models)
- [ir_Corona_test.cpp](../references/IRremoteESP8266/test/ir_Corona_test.cpp) (waveform and state test cases)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
