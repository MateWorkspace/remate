# Whirlpool A/C

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `WHIRLPOOL_AC`. The relevant implementation entry points are `IRsend::sendWhirlpoolAC`, `IRrecv::decodeWhirlpoolAC`.

The source identifies Whirlpool DG11J1-3A remote, Whirlpool DG11J1-04 remote, Whirlpool DG11J1-91 remote, Whirlpool SPIS409L A/C, Whirlpool SPIS412L A/C, Whirlpool SPIW409L A/C, Whirlpool SPIW412L A/C, Whirlpool SPIW418L A/C.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendWhirlpoolAC` | 8950 µs | 4484 µs | 597 µs | 1649 µs | 597 µs | 533 µs | 597 µs | 7920 µs | 38000 Hz | 50% |
| `sendWhirlpoolAC` | 0 µs | 0 µs | 597 µs | 1649 µs | 597 µs | 533 µs | 597 µs | 7920 µs | 38000 Hz | 50% |
| `sendWhirlpoolAC` | 0 µs | 0 µs | 597 µs | 1649 µs | 597 µs | 533 µs | 597 µs | 100000 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 168 bits.

- `sendWhirlpoolAC` sends 6 payload bytes from `data`, LSB first within each byte, in buffer order.
- `sendWhirlpoolAC` sends 8 payload bytes from `data + 6`, LSB first within each byte, in buffer order.
- `sendWhirlpoolAC` sends 7 payload bytes from `data + 14`, LSB first within each byte, in buffer order.

In `WhirlpoolProtocol` byte 2, the source lists these low-to-high bit fields: `Fan` 0–1, `Power` 2, `Sleep` 3, `Swing1` 7.

In `WhirlpoolProtocol` byte 3, the source lists these low-to-high bit fields: `Mode` 0–2, `Temp` 4–7.

In `WhirlpoolProtocol` byte 5, the source lists these low-to-high bit fields: `Super1` 4, `Super2` 7.

In `WhirlpoolProtocol` byte 6, the source lists these low-to-high bit fields: `ClockHours` 0–4, `LightOff` 5.

In `WhirlpoolProtocol` byte 7, the source lists these low-to-high bit fields: `ClockMins` 0–5, `OffTimerEnabled` 7.

In `WhirlpoolProtocol` byte 8, the source lists these low-to-high bit fields: `OffHours` 0–4, `Swing2` 6.

In `WhirlpoolProtocol` byte 9, the source lists these low-to-high bit fields: `OffMins` 0–5, `OnTimerEnabled` 7.

In `WhirlpoolProtocol` byte 10, the source lists these low-to-high bit fields: `OnHours` 0–4.

In `WhirlpoolProtocol` byte 11, the source lists these low-to-high bit fields: `OnMins` 0–5.

In `WhirlpoolProtocol` byte 13, the source lists these low-to-high bit fields: `Sum1` 0–7.

In `WhirlpoolProtocol` byte 15, the source lists these low-to-high bit fields: `Cmd` 0–7.

In `WhirlpoolProtocol` byte 18, the source lists these low-to-high bit fields: `J191` 3.

In `WhirlpoolProtocol` byte 20, the source lists these low-to-high bit fields: `Sum2` 0–7.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRWhirlpoolAc` | `setRaw`, `setModel`, `setTemp`, `setMode`, `setFan`, `setSwing`, `setLight`, `setClock`, `setOffTimer`, `setOnTimer`, `setPowerToggle`, `setSleep`, `setSuper`, `setCommand` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `WhirlpoolProtocol` | `Fan` (2), `Power` (1), `Sleep` (1), `Swing1` (1), `Mode` (3), `Temp` (4), `Super1` (1), `Super2` (1), `ClockHours` (5), `LightOff` (1), `ClockMins` (6), `OffTimerEnabled` (1), `OffHours` (5), `Swing2` (1), `OffMins` (6), `OnTimerEnabled` (1), `OnHours` (5), `OnMins` (6), `Sum1` (8), `Cmd` (8), `J191` (1), `Sum2` (8) |

| Native state constant | Value |
| --- | --- |
| `kWhirlpoolAcHeat` | 0 |
| `kWhirlpoolAcAuto` | 1 |
| `kWhirlpoolAcCool` | 2 |
| `kWhirlpoolAcDry` | 3 |
| `kWhirlpoolAcFan` | 4 |
| `kWhirlpoolAcFanAuto` | 0 |
| `kWhirlpoolAcFanHigh` | 1 |
| `kWhirlpoolAcFanMedium` | 2 |
| `kWhirlpoolAcFanLow` | 3 |
| `kWhirlpoolAcMinTemp` | 18 |
| `kWhirlpoolAcMaxTemp` | 32 |
| `kWhirlpoolAcAutoTemp` | 23 |
| `kWhirlpoolAcCommandLight` | 0 |
| `kWhirlpoolAcCommandPower` | 1 |
| `kWhirlpoolAcCommandTemp` | 2 |
| `kWhirlpoolAcCommandSleep` | 3 |
| `kWhirlpoolAcCommandSuper` | 4 |
| `kWhirlpoolAcCommandOnTimer` | 5 |
| `kWhirlpoolAcCommandMode` | 6 |
| `kWhirlpoolAcCommandSwing` | 7 |
| `kWhirlpoolAcCommandIFeel` | 13 |
| `kWhirlpoolAcCommandFanSpeed` | 17 |
| `kWhirlpoolAcCommand6thSense` | 23 |
| `kWhirlpoolAcCommandOffTimer` | 29 |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendWhirlpoolAC`.

- `sendWhirlpoolAC` passes 0 extra repeat(s) to the generic sender for this burst group.

State integrity is implemented by these helpers:

- `IRWhirlpoolAc::validChecksum` uses `xorBytes`
- `IRWhirlpoolAc::checksum` uses `xorBytes` writes `_.Sum1 = xorBytes(_.raw + 2, kWhirlpoolAcChecksumByte1 - 1 - 2)`, `_.Sum2 = xorBytes(_.raw + kWhirlpoolAcChecksumByte1 + 1, kWhirlpoolAcChecksumByte2 - kWhirlpoolAcChecksumByte1 - 1)`

## References

- [ir_Whirlpool.cpp](../references/IRremoteESP8266/src/ir_Whirlpool.cpp) (sendWhirlpoolAC, decodeWhirlpoolAC)
- [ir_Whirlpool.h](../references/IRremoteESP8266/src/ir_Whirlpool.h) (state fields, constants, and supported models)
- [ir_Whirlpool_test.cpp](../references/IRremoteESP8266/test/ir_Whirlpool_test.cpp) (waveform and state test cases)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
