# Carrier A/C 128

## Overview

**Statefulness:** Stateful. Provisional. The library handles the payload as an A/C state buffer. The operating fields are unverified.

The bundled IRremoteESP8266 library identifies this format as `CARRIER_AC128`. The relevant implementation entry points are `IRsend::sendCarrierAC128`, `IRrecv::decodeCarrierAC128`.

The source identifies Carrier 40GKX0E2006 remote.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendCarrierAC128` | 4600 µs | 2600 µs | 340 µs | 1000 µs | 340 µs | 400 µs | 340 µs | 20600 µs | 38000 Hz | 50% |
| `sendCarrierAC128` | 9300 µs | 5000 µs | 340 µs | 1000 µs | 340 µs | 400 µs | 340 µs | 20600 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

- `sendCarrierAC128` enables a carrier of 38000 Hz at 50% duty.
- `sendCarrierAC128` also emits protocol-specific pulses outside the generic burst calls: mark 4600 µs, space 6700 µs, space 100000 µs. Check the sender for loop and branch placement.

## Frame Layout

The library dispatcher reports a default message width of 128 bits.

- `sendCarrierAC128` sends `nbytes / 2` payload bytes from `data`, LSB first within each byte, in buffer order.
- `sendCarrierAC128` sends `nbytes / 2` payload bytes from `data + (nbytes / 2)`, LSB first within each byte, in buffer order.

## Commands and Buttons

Unknown. The transmitter accepts a payload; the source does not identify a verified button table in this entry.

## Device State

Unknown. See the frame and encoding sections for the payload fields established by the implementation.

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendCarrierAC128`.

- `sendCarrierAC128` passes 0 extra repeat(s) to the generic sender for this burst group.

Integrity field details are unverified unless identified in the frame layout or cited sender.

## References

- [ir_Carrier.cpp](../references/IRremoteESP8266/src/ir_Carrier.cpp) (sendCarrierAC128, decodeCarrierAC128)
- [ir_Carrier.h](../references/IRremoteESP8266/src/ir_Carrier.h) (state fields, constants, and supported models)
- [ir_Carrier_test.cpp](../references/IRremoteESP8266/test/ir_Carrier_test.cpp) (waveform and state test cases)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
- [IRremoteESP8266 IRutils.cpp](../references/IRremoteESP8266/src/IRutils.cpp) (hasACState).
