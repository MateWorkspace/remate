# Toshiba A/C

## Overview

**Statefulness:** Stateful. Full frames carry operating settings. Some short frames update an individual setting and leave the rest of the previous state in place.

The bundled IRremoteESP8266 library identifies this format as `TOSHIBA_AC`. The relevant implementation entry points are `IRsend::sendToshibaAC`, `IRrecv::decodeToshibaAC`.

The source identifies Toshiba RAS-B13N3KV2, Toshiba Akita EVO II, Toshiba RAS-B13N3KVP-E, Toshiba RAS 18SKP-ES, Toshiba WH-TA04NE, Toshiba WC-L03SE, Toshiba WH-UB03NJ remote, Toshiba RAS-2558V A/C, Toshiba WH-TA01JE remote, Toshiba RAS-25SKVP2-ND A/C, Carrier 42NQV060M2 / 38NYV060M2 A/C, Carrier 42NQV050M2 / 38NYV050M2 A/C, Carrier 42NQV035M2 / 38NYV035M2 A/C, Carrier 42NQV025M2 / 38NYV025M2 A/C.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendToshibaAC` | 4400 µs | 4300 µs | 580 µs | 1600 µs | 580 µs | 490 µs | 580 µs | 7400 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 72 bits.

- `sendToshibaAC` sends `nbytes` payload bytes from `data`, MSB first within each byte, in buffer order.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRToshibaAC` | `setStateLength`, `setRaw`, `on`, `off`, `setPower`, `setTemp`, `setFan`, `setSwing`, `setMode`, `setTurbo`, `setEcono`, `setFilter`, `setModel` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `ToshibaProtocol` | `Length` (4), `Model` (4), `LongMsg` (1), `ShortMsg` (1), `Swing` (3), `Temp` (4), `Mode` (3), `Fan` (3), `Filter` (1), `EcoTurbo` (8) |

| Native state constant | Value |
| --- | --- |
| `kToshibaAcSwingStep` | 0 |
| `kToshibaAcSwingOn` | 1 |
| `kToshibaAcSwingOff` | 2 |
| `kToshibaAcSwingToggle` | 4 |
| `kToshibaAcMinTemp` | 17 |
| `kToshibaAcMaxTemp` | 30 |
| `kToshibaAcAuto` | 0 |
| `kToshibaAcCool` | 1 |
| `kToshibaAcDry` | 2 |
| `kToshibaAcHeat` | 3 |
| `kToshibaAcFan` | 4 |
| `kToshibaAcFanAuto` | 0 |
| `kToshibaAcFanMin` | 1 |
| `kToshibaAcFanMed` | 3 |
| `kToshibaAcFanMax` | 5 |
| `kToshibaAcTurboOn` | 1 |
| `kToshibaAcEconoOn` | 3 |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendToshibaAC`.

The generic dispatch enforces at least 1 additional repeat(s) for the integer-payload path when applicable. Individual senders can apply their own sequence.

- `sendToshibaAC` passes `repeat` extra repeat(s) to the generic sender for this burst group.

State integrity is implemented by these helpers:

- `IRToshibaAC::calcChecksum` uses `xorBytes` with result `length ? xorBytes(state, length - 1) : 0`
- `IRToshibaAC::validChecksum` uses `calcChecksum`, `checkInvertedBytePairs`
- `IRToshibaAC::checksum` uses `invertBytePairs`, `calcChecksum` writes `_.ShortMsg = (getStateLength() == kToshibaACStateLengthShort)`, `_.LongMsg = (getStateLength() == kToshibaACStateLengthLong)`, `_.raw[length - 1] = calcChecksum(_.raw, length)`

## References

- [ir_Toshiba.cpp](../references/IRremoteESP8266/src/ir_Toshiba.cpp) (sendToshibaAC, decodeToshibaAC)
- [ir_Toshiba.h](../references/IRremoteESP8266/src/ir_Toshiba.h) (state fields, constants, and supported models)
- [ir_Toshiba_test.cpp](../references/IRremoteESP8266/test/ir_Toshiba_test.cpp) (waveform and state test cases)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
