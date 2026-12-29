# Onkyo

## Overview

**Statefulness:** Stateless.

Onkyo is the Arduino-IRremote name for an NEC-family interpretation that uses the entire address and command words. The library also calls it NECext in some contexts. Other uses of Extended NEC may retain an 8-bit command and its complement.

## Signal and Timing

38 kHz carrier and 30% Arduino-IRremote default duty. A full frame begins with an 8,960 µs mark and a 4,480 µs space. Each symbol uses a 560 µs mark and a 560 µs space for 0 or a 1,680 µs space for 1. A 560 µs stop mark ends the frame. Short repeats consist of an 8,960 µs mark, a 2,240 µs space and a 560 µs mark. The sender schedules frames 110 ms apart, start to start.

## Frame Layout

32 bits, LSB first. The low 16 bits are the address and the high 16 bits are the command. Both words are unrestricted by complement checks, and each is sent low byte first.

## Commands and Buttons

Unknown. The implementation exposes command data without a button map.

## Device State

Not applicable. The frame carries a command and contains no device-state snapshot.

## Encoding and Transmission

Set `raw = (command << 16) | address`. In `UnitTest`, address `0x0102` and command `0x0304` encode as `0x03040102`, sent as `02 01 04 03`. Emit short repeats for a held button. The automatic decoder can reduce a complement-shaped address to eight bits or classify a complement-shaped command as NEC. `DECODE_ONKYO` forces the full 16-bit interpretation.

## References

- [Arduino-IRremote](../references/Arduino-IRremote/src/ir_NEC.hpp), `sendOnkyo`, `sendNECRepeat` and `decodeNEC`.
- [Arduino-IRremote](../references/Arduino-IRremote/README.md#nec-extended-nec-onkyo-openlasir), NEC-family ambiguity.
- [Arduino-IRremote](../references/Arduino-IRremote/examples/UnitTest/UnitTest.ino), Onkyo `0x03040102` example.
- [Arduino-IRremote](../references/Arduino-IRremote/src/IRremote.hpp), IR_SEND_DUTY_CYCLE_PERCENT (30% library default).
