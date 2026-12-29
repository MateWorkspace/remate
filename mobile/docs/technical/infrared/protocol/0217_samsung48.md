# Samsung48

## Overview

**Statefulness:** Stateless.

Samsung48 extends Samsung pulse-distance signaling to a 48-bit payload with a 16-bit address and two command bytes accompanied by complements.

## Signal and Timing

38 kHz carrier and 30% Arduino-IRremote default duty. The header is a 4,480 µs mark and 4,480 µs space. Each bit uses a 560 µs mark, with 560 µs space for `0` and 1,680 µs space for `1`. The stop mark is 560 µs. Full frames repeat on a nominal 110 ms start-to-start period. The idle gap is the period minus the frame duration.

## Frame Layout

48 bits, LSB first. The canonical wire byte order is address low byte, address high byte, command low byte, its complement, command high byte, its complement. The two complement pairs each preserve an independent command byte.

## Commands and Buttons

Unknown. The implementation exposes command data without a button map.

## Device State

Not applicable. The frame carries a command and contains no device-state snapshot.

## Encoding and Transmission

For each command byte `c` append `c` then `~c & 0xFF` to the address bytes. Send the header, 48 data symbols, and stop mark. Repeat the full frame. The demo sends address `0x0102` and command `0x5634`, which packs as bytes `02 01 34 CB 56 A9`. The current decoder only sets the parity failure flag if both complement pairs fail, so check each pair independently when validating a stored frame.

## References

- [Arduino-IRremote](../references/Arduino-IRremote/src/ir_Samsung.hpp), `SAMSUNG48_BITS`, `SamsungProtocolConstants`, `sendSamsung48` and `decodeSamsung`.
- [Arduino-IRremote](../references/Arduino-IRremote/examples/SendDemo/IRremote_SendDemo_ReceiveDemo.log), `0x0102` / `0x5634` example.
- [Arduino-IRremote](../references/Arduino-IRremote/src/IRremote.hpp), IR_SEND_DUTY_CYCLE_PERCENT (30% library default).
