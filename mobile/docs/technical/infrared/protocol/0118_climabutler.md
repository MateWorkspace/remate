# Clima-Butler

## Overview

**Statefulness:** Stateless. Provisional for the documented replay of individual captures. The source identifies a Power Off capture but does not establish the contents of the operating state.

The bundled IRremoteESP8266 library identifies this format as `CLIMABUTLER`. The relevant implementation entry points are `IRsend::sendClimaButler`, `IRrecv::decodeClimaButler`.

The source identifies Clima-Butler AR-715 remote, Clima-Butler RCS-SD43UWI A/C.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendClimaButler` | 511 µs | 3492 µs | 511 µs | 1540 µs | 511 µs | 548 µs | 511 µs | 3492 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

- `sendClimaButler` enables a carrier of 38000 Hz at 50% duty.
- `sendClimaButler` also emits protocol-specific pulses outside the generic burst calls: mark 511 µs, space 100000 µs. Check the sender for loop and branch placement.

## Frame Layout

The library dispatcher reports a default message width of 52 bits.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| command | `0` |
| address | `0` |

- `sendClimaButler` sends `nbits` payload bits from `data`, MSB first.

## Commands and Buttons

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeClimaButler, RealExample` | value `0x8000000058802`, address `0x0`, command `0x0` |
| `TestDecodeClimaButler, SyntheticExample` | value `0x8000000058802`, address `0x0`, command `0x0` |

## Device State

Unknown. The source exposes the captured or transmitted word; a separate device state model is unverified.

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendClimaButler`.

- `sendClimaButler` passes 0 extra repeat(s) to the generic sender for this burst group.

Integrity field details are unverified unless identified in the frame layout or cited sender.

For test vectors and waveform expectations, see the test cases cited below.

## References

- [ir_ClimaButler.cpp](../references/IRremoteESP8266/src/ir_ClimaButler.cpp) (sendClimaButler, decodeClimaButler)
- [ir_ClimaButler_test.cpp](../references/IRremoteESP8266/test/ir_ClimaButler_test.cpp) (TestDecodeClimaButler, RealExample, TestDecodeClimaButler, SyntheticExample)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
