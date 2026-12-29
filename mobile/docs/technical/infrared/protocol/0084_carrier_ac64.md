# Carrier A/C 64

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `CARRIER_AC64`. The relevant implementation entry points are `IRsend::sendCarrierAC64`, `IRrecv::decodeCarrierAC64`.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendCarrierAC64` | 8940 µs | 4556 µs | 503 µs | 1736 µs | 503 µs | 615 µs | 503 µs | 100000 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 64 bits.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| address | `0` |
| command | `0` |

- `sendCarrierAC64` sends `nbits` payload bits from `data`, LSB first.

In `CarrierProtocol` byte 2, the source lists these low-to-high bit fields: `Sum` 0–3, `Mode` 4–5, `Fan` 6–7.

In `CarrierProtocol` byte 3, the source lists these low-to-high bit fields: `Temp` 0–3, `SwingV` 5.

In `CarrierProtocol` byte 4, the source lists these low-to-high bit fields: `Power` 4, `OffTimerEnable` 5, `OnTimerEnable` 6, `Sleep` 7.

In `CarrierProtocol` byte 6, the source lists these low-to-high bit fields: `OnTimer` 4–7.

In `CarrierProtocol` byte 7, the source lists these low-to-high bit fields: `OffTimer` 4–7.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRCarrierAc64` | `setRaw`, `setTemp`, `setPower`, `on`, `off`, `setMode`, `setFan`, `setSwingV`, `setSleep`, `setOnTimer`, `setOffTimer` |

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeCarrierAC64, RealExample` | value `0x404000102E5E5584`, address `0`, command `0` |
| `TestDecodeCarrierAC64, SyntheticExample` | value `0x404000102E5E5584`, address `0`, command `0` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `CarrierProtocol` | `Sum` (4), `Mode` (2), `Fan` (2), `Temp` (4), `SwingV` (1), `Power` (1), `OffTimerEnable` (1), `OnTimerEnable` (1), `Sleep` (1), `OnTimer` (4), `OffTimer` (4) |

| Native state constant | Value |
| --- | --- |
| `kCarrierAc64Heat` | 1 |
| `kCarrierAc64Cool` | 2 |
| `kCarrierAc64Fan` | 3 |
| `kCarrierAc64FanAuto` | 0 |
| `kCarrierAc64FanLow` | 1 |
| `kCarrierAc64FanMedium` | 2 |
| `kCarrierAc64FanHigh` | 3 |
| `kCarrierAc64MinTemp` | 16 |
| `kCarrierAc64MaxTemp` | 30 |
| `kCarrierAc64TimerMax` | 9 |
| `kCarrierAc64TimerMin` | 1 |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendCarrierAC64`.

- `sendCarrierAC64` passes `repeat` extra repeat(s) to the generic sender for this burst group.

State integrity is implemented by these helpers:

- `IRCarrierAc64::calcChecksum` with result `result & 0xF`
- `IRCarrierAc64::validChecksum` uses `calcChecksum` with result `(GETBITS64(state, kCarrierAc64ChecksumOffset, kCarrierAc64ChecksumSize) == calcChecksum(state))`
- `IRCarrierAc64::checksum` uses `calcChecksum` writes `_.Sum = calcChecksum(_.raw)`

For test vectors and waveform expectations, see the test cases cited below.

## References

- [ir_Carrier.cpp](../references/IRremoteESP8266/src/ir_Carrier.cpp) (sendCarrierAC64, decodeCarrierAC64)
- [ir_Carrier.h](../references/IRremoteESP8266/src/ir_Carrier.h) (state fields, constants, and supported models)
- [ir_Carrier_test.cpp](../references/IRremoteESP8266/test/ir_Carrier_test.cpp) (TestDecodeCarrierAC64, RealExample, TestDecodeCarrierAC64, SyntheticExample)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
