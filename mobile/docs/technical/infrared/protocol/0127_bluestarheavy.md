# Blue Star Heavy

## Overview

**Statefulness:** Stateful. Provisional. The library groups this captured A/C payload with its state-buffer formats. The operating fields are unverified.

The bundled IRremoteESP8266 library identifies this format as `BLUESTARHEAVY`. The relevant implementation entry points are `IRsend::sendBluestarHeavy`, `IRrecv::decodeBluestarHeavy`.

The source identifies Bluestar D716LXM0535A2400313 (Remote).

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendBluestarHeavy` | 4912 µs | 5058 µs | 465 µs | 572 µs | 465 µs | 1548 µs | 4912 µs | 100000 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 104 bits.

- `sendBluestarHeavy` sends `nbytes` payload bytes from `data`, MSB first within each byte, in buffer order.

## Commands and Buttons

Unknown. The transmitter accepts a payload; the source does not identify a verified button table in this entry.

## Device State

Unknown. The source exposes the captured or transmitted word; a separate device state model is unverified.

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendBluestarHeavy`.

- `sendBluestarHeavy` passes `repeat` extra repeat(s) to the generic sender for this burst group.

Integrity field details are unverified unless identified in the frame layout or cited sender.

## References

- [ir_BluestarHeavy.cpp](../references/IRremoteESP8266/src/ir_BluestarHeavy.cpp) (sendBluestarHeavy, decodeBluestarHeavy)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
- [IRremoteESP8266 IRutils.cpp](../references/IRremoteESP8266/src/IRutils.cpp) (hasACState).
