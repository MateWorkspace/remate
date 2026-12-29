# Teknopoint

## Overview

**Statefulness:** Stateful. The implementation points to the TCL112 A/C settings model with the Teknopoint remote profile.

The bundled IRremoteESP8266 library identifies this format as `TEKNOPOINT`. The relevant implementation entry points are `IRsend::sendTeknopoint`, `IRrecv::decodeTeknopoint`.

The source identifies Teknopoint Allegro SSA-09H A/C, Teknopoint GZ-055B-E1 remote, Teknopoint GZ01-BEJ0-000 remote.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendTeknopoint` | 3600 µs | 1600 µs | 477 µs | 1200 µs | 477 µs | 530 µs | 477 µs | 100000 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 112 bits.

- `sendTeknopoint` sends `nbytes` payload bytes from `data`, LSB first within each byte, in buffer order.

## Commands and Buttons

Unknown. The transmitter accepts a payload; the source does not identify a verified button table in this entry.

## Device State

Unknown. The source exposes the captured or transmitted word; a separate device state model is unverified.

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendTeknopoint`.

- `sendTeknopoint` passes `repeat` extra repeat(s) to the generic sender for this burst group.

Consult `sumBytes` for integrity validation.

## References

- [ir_Teknopoint.cpp](../references/IRremoteESP8266/src/ir_Teknopoint.cpp) (sendTeknopoint, decodeTeknopoint)
- [ir_Teknopoint_test.cpp](../references/IRremoteESP8266/test/ir_Teknopoint_test.cpp) (waveform and state test cases)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
