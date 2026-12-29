# Carrier A/C 84

## Overview

**Statefulness:** Stateful. Provisional. The library handles the payload as an A/C state buffer. The operating fields are unverified.

The bundled IRremoteESP8266 library identifies this format as `CARRIER_AC84`. The relevant implementation entry points are `IRsend::sendCarrierAC84`, `IRrecv::decodeCarrierAC84`.

The source identifies Carrier 3021203 RR03-S-Remote, Carrier 342WM100CT A/C.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendCarrierAC84` | 5850 µs | 1175 µs | 1175 µs | 430 µs | 430 µs | 1175 µs | 0 µs | 0 µs | 38000 Hz | 33% |
| `sendCarrierAC84` | 0 µs | 0 µs | 1175 µs | 430 µs | 430 µs | 1175 µs | 1175 µs | 100000 µs | 38000 Hz | 33% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 84 bits.

- `sendCarrierAC84` sends 4 payload bits from `GETBITS64(data[0], 0, kCarrierAc84ExtraBits)`, LSB first.
- `sendCarrierAC84` sends `nbytes - 1` payload bytes from `data + 1`, LSB first within each byte, in buffer order.

## Commands and Buttons

Unknown. The transmitter accepts a payload; the source does not identify a verified button table in this entry.

## Device State

Unknown. See the frame and encoding sections for the payload fields established by the implementation.

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendCarrierAC84`.

- `sendCarrierAC84` passes 0 extra repeat(s) to the generic sender for this burst group.

Integrity field details are unverified unless identified in the frame layout or cited sender.

## References

- [ir_Carrier.cpp](../references/IRremoteESP8266/src/ir_Carrier.cpp) (sendCarrierAC84, decodeCarrierAC84)
- [ir_Carrier.h](../references/IRremoteESP8266/src/ir_Carrier.h) (state fields, constants, and supported models)
- [ir_Carrier_test.cpp](../references/IRremoteESP8266/test/ir_Carrier_test.cpp) (waveform and state test cases)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
- [IRremoteESP8266 IRutils.cpp](../references/IRremoteESP8266/src/IRutils.cpp) (hasACState).
