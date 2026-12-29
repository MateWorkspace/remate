# Kaseikyo

## Overview

**Statefulness:** Stateless.

Kaseikyo is the 48-bit pulse-distance family that Arduino-IRremote uses for Panasonic and several other vendors. Arduino-IRremote reports `KASEIKYO` for vendor IDs outside its Panasonic, Denon, JVC, Mitsubishi and Sharp cases, and returns the vendor ID in its `extra` field.

## Signal and Timing

37 kHz carrier and 30% Arduino-IRremote default duty. The header is a 3,456 µs mark and a 1,728 µs space. Each bit has a 432 µs mark followed by 432 µs for `0` or 1,296 µs for `1`. The frame ends with a 432 µs stop mark. Repeats are full frames on a nominal 130 ms start-to-start period. The idle gap is the period minus the frame duration.

## Frame Layout

48 bits, LSB first, in wire order.

| Width | Field |
| --- | --- |
| 16 bits | Vendor ID, low byte first |
| 4 bits | XOR of the four Vendor ID nibbles |
| 12 bits | Address, low bits first |
| 8 bits | Command |
| 8 bits | XOR of the three preceding bytes after the Vendor ID |

Other sources summarized in the implementation subdivide the address and command fields differently. The table uses the library’s 12-bit address and 8-bit command interpretation.

## Commands and Buttons

Unknown. The implementation exposes command data without a button map.

## Device State

Not applicable. The frame carries a command and contains no device-state snapshot.

## Encoding and Transmission

Form `w = (address << 4) | vendor_parity`. Send the vendor ID low byte first, then `w` low byte first, then the command, then `(w & 0xFF) ^ (w >> 8) ^ command`. Transmit the header, 48 bits and stop mark for each frame. The decoder reports failed integrity checks using its parity flag.

The source’s Panasonic-family capture (`vendor = 0x2002`, `address = 0xFF1`, `command = 0x76`) gives vendor parity `0` and wire bytes `02 20 10 FF 76 99`.

## References

- [Arduino-IRremote](../references/Arduino-IRremote/src/ir_Kaseikyo.hpp), vendor ID definitions, `KaseikyoProtocolConstants`, `sendKaseikyo` and `decodeKaseikyo`.
- [Arduino-IRremote](../references/Arduino-IRremote/src/IRProtocol.h), `KASEIKYO_KHZ`.
- [Arduino-IRremote](../references/Arduino-IRremote/src/IRremote.hpp), IR_SEND_DUTY_CYCLE_PERCENT (30% library default).
