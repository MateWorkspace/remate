# Airwell

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `AIRWELL`. The relevant implementation entry points are `IRsend::sendAirwell`, `IRrecv::decodeAirwell`.

The source identifies Airwell RC08W remote, Airwell RC04 remote, Airwell DLS 21 DCI R410 AW A/C.

## Signal and Timing

- `sendAirwell` uses Manchester with 950 µs half-bit, header 2850 µs mark / 2850 µs space, footer 0 µs, gap 0 µs, carrier 38000 Hz, and duty 50%.
- `sendAirwell` also emits protocol-specific pulses outside the generic burst calls: space 100000 µs. Check the sender for loop and branch placement.

## Frame Layout

The library dispatcher reports a default message width of 34 bits.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| address | `0` |
| command | `0` |

- `sendAirwell` supplies `nbits` Manchester bits from `data`. Bit-order flag: `true`. Convention flag: `false`.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRAirwellAc` | `setRaw`, `setPowerToggle`, `setMode`, `setFan`, `setTemp` |

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeAirwell, RealExample` | value `0x2B0D0181B`, address `0x0`, command `0x0`, value `0x270F8181B` |
| `TestDecodeAirwell, SyntheticExample` | value `0x2B0D0181B`, address `0x0`, command `0x0`, value `0x60080002`, value `0x70F8181B` |
| `TestDecodeAirwell, RealExample2` | value `0xB0C0181B`, address `0x0`, command `0x0` |
| `TestDecodeAirwell, RealExample3` | value `0x60080002`, address `0x0`, command `0x0` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `AirwellProtocol` | `Temp` (4), `Fan` (2), `Mode` (3), `PowerToggle` (1) |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendAirwell`.

The generic dispatch enforces at least 2 additional repeat(s) for the integer-payload path when applicable. Individual senders can apply their own sequence.

- `sendAirwell` supplies `repeat` extra repeat(s) to the Manchester sender.

Integrity field details are unverified unless identified in the frame layout or cited sender.

For test vectors and waveform expectations, see the test cases cited below.

## References

- [ir_Airwell.cpp](../references/IRremoteESP8266/src/ir_Airwell.cpp) (sendAirwell, decodeAirwell)
- [ir_Airwell.h](../references/IRremoteESP8266/src/ir_Airwell.h) (state fields, constants, and supported models)
- [ir_Airwell_test.cpp](../references/IRremoteESP8266/test/ir_Airwell_test.cpp) (TestDecodeAirwell, RealExample, TestDecodeAirwell, SyntheticExample, TestDecodeAirwell, RealExample2, TestDecodeAirwell, RealExample3)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
