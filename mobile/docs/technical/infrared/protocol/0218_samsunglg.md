# SamsungLG

## Overview

**Statefulness:** Stateless.

SamsungLG uses a Samsung32-style command frame with a short hold repeat. Arduino-IRremote identifies the LG remote model `6711R1P071A` as a source of that repeat.

## Signal and Timing

38 kHz carrier and 30% Arduino-IRremote default duty. The header is a 4,480 µs mark and 4,480 µs space. Each bit uses a 560 µs mark, with 560 µs space for `0` and 1,680 µs space for `1`. The stop mark is 560 µs. The repeat sends a 4,480 µs mark, a 4,480 µs space, a 560 µs mark, a 560 µs space and a 560 µs mark. Frames are scheduled 110 ms apart, start to start.

## Frame Layout

32 data bits, LSB first. The sender places the address low byte first, duplicating the byte for an 8-bit address. Then it sends the low eight bits of the command and their complement. The short repeat carries a fixed mark/space sequence with no address or command.

## Commands and Buttons

Unknown. The implementation exposes command data without a button map.

## Device State

Not applicable. The frame carries a command and contains no device-state snapshot.

## Encoding and Transmission

Encode address `A` under `0x100` as bytes `A A`. For a 16-bit address send its two bytes low first. Append command `C` and `~C & 0xFF`. Send the full frame once and use the short repeat on holds. The current `decodeSamsung` labels full 32-bit frames `SAMSUNG` and checks the prior protocol for `SAMSUNGLG` before labeling a short repeat. This limits automatic detection of the named variant in this revision.

## References

- [Arduino-IRremote](../references/Arduino-IRremote/src/ir_Samsung.hpp), remote model comment, `SamsungLGProtocolConstants`, `sendSamsungLG`, `sendSamsungLGRepeat` and `decodeSamsung`.
- [Arduino-IRremote](../references/Arduino-IRremote/README.md#samsung-samsunglg), hold behavior.
- [Arduino-IRremote](../references/Arduino-IRremote/src/IRremote.hpp), IR_SEND_DUTY_CYCLE_PERCENT (30% library default).
