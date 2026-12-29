# Kaseikyo Mitsubishi

## Overview

**Statefulness:** Stateless.

Arduino-IRremote identifies this Kaseikyo variant by the Mitsubishi vendor ID `0xCB23` and labels it `KASEIKYO_MITSUBISHI`. The Mitsubishi vendor field identifies the Kaseikyo variant.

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

The fixed Vendor ID is `0xCB23` and its parity nibble is `0x6`.

## Commands and Buttons

Unknown. The implementation exposes command data without a button map.

## Device State

Not applicable. The frame carries a command and contains no device-state snapshot.

## Encoding and Transmission

Form `w = (address << 4) | vendor_parity`. Send the vendor ID low byte first, then `w` low byte first, then the command, then `(w & 0xFF) ^ (w >> 8) ^ command`. Transmit the header, 48 bits and stop mark for each frame. The decoder reports failed integrity checks using its parity flag.

Applying the source encoder to address `0x123` and command `0x45` gives the illustrative wire bytes `23 CB 36 12 45 61`.

## References

- [Arduino-IRremote](../references/Arduino-IRremote/src/ir_Kaseikyo.hpp), vendor ID definitions, `KaseikyoProtocolConstants`, `sendKaseikyo` and `decodeKaseikyo`.
- [Arduino-IRremote](../references/Arduino-IRremote/src/IRProtocol.h), `KASEIKYO_KHZ`.
- [Arduino-IRremote](../references/Arduino-IRremote/src/IRremote.hpp), IR_SEND_DUTY_CYCLE_PERCENT (30% library default).
