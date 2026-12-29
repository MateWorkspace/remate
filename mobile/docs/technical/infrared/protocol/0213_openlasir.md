# OpenLASIR

## Overview

**Statefulness:** Stateless.

OpenLASIR carries device, badge, and base-station messages using NEC pulse timing. Its command word contains a device ID, a mode, and a data field.

## Signal and Timing

38 kHz carrier and 30% Arduino-IRremote default duty. A full frame begins with an 8,960 µs mark and a 4,480 µs space. Each symbol uses a 560 µs mark and a 560 µs space for 0 or a 1,680 µs space for 1. A 560 µs stop mark ends the frame. Short repeats consist of an 8,960 µs mark, a 2,240 µs space and a 560 µs mark. The sender schedules frames 110 ms apart, start to start.

## Frame Layout

32 bits, LSB first, with these fields in wire order.

| Bits | Data |
| --- | --- |
| 0–7 | Block ID |
| 8–15 | Bitwise complement of Block ID |
| 16–23 | Device ID |
| 24–28 | Mode |
| 29–31 | Data |

## Commands and Buttons

Mode `0` is a laser-tag game event. Modes `1` and `2` announce user and base-station presence. Modes `3`/`4`, `5`/`6` and `7`/`8` are initiation/response pairs for user-to-user, user-to-base and base-to-user handshakes. Modes `9` and `10` set color temporarily and persistently, respectively. Mode `11` requests a receiver-defined interaction. Modes `12`–`31` are reserved.

## Device State

Frames carry IDs and the data for one operation. Where the data selects a color, `0`–`7` select cyan, magenta, yellow, green, red, blue, orange and white, in that order. Mode `10` asks the receiving device to remember that color. The persistence mechanism is device-specific.

## Encoding and Transmission

Pack `command = device_id | ((mode & 0x1F) << 8) | ((data & 7) << 13)`. Place the block ID and its complement in the first two bytes, followed by the command word low byte first. The decoder requires the block bytes to be complements and skips a frame if the command bytes also form a complement pair, which would resemble NEC. Arduino-IRremote can interpret these same pulses as Onkyo when that decoding mode is selected. Use the short repeat for holds.

## References

- [Arduino-IRremote](../references/Arduino-IRremote/src/ir_OpenLASIR.hpp), `OPENLASIR_MODE_*`, `OPENLASIR_COLOR_*`, `computeOpenLASIRRawCommand`, `sendOpenLASIR` and `decodeOpenLASIR`.
- [Arduino-IRremote](../references/Arduino-IRremote/src/ir_NEC.hpp), shared `NECProtocolConstants` and `sendNECRepeat`.
- [Arduino-IRremote](../references/Arduino-IRremote/src/IRremote.hpp), IR_SEND_DUTY_CYCLE_PERCENT (30% library default).
