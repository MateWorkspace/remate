# Apple Remote

## Overview

**Statefulness:** Stateless.

Apple Remote frames use NEC pulse timing with the fixed Apple prefix `0x87EE`. Arduino-IRremote exposes the remote device ID as its decoded address.

## Signal and Timing

38 kHz carrier and 30% Arduino-IRremote default duty. A full frame begins with an 8,960 µs mark and a 4,480 µs space. Each symbol uses a 560 µs mark and a 560 µs space for 0 or a 1,680 µs space for 1. A 560 µs stop mark ends the frame. Short repeats consist of an 8,960 µs mark, a 2,240 µs space and a 560 µs mark. The sender schedules frames 110 ms apart, start to start.

## Frame Layout

32 bits, least significant bit (LSB) first. The bytes in transmission order are `0xEE`, `0x87`, the 8-bit command byte and the 8-bit device ID. The implementation passes through the full command byte, including any parity already present in the supplied value. The field order here follows the sender and decoder.

## Commands and Buttons

Unknown. The implementation exposes command data without a button map.

## Device State

The device ID identifies the remote. Receiver pairing behavior and state changes by button are unknown.

## Encoding and Transmission

Set `raw = (device_id << 24) | (command << 16) | 0x87EE`. Emit the 32 bits and the stop mark. For the source’s example device ID `0xD7`, the wire bytes are `EE 87 <command> D7`. Emit short repeats for a held button. The decoder associates each repeat with the preceding full frame.

## References

- [Arduino-IRremote](../references/Arduino-IRremote/src/ir_NEC.hpp), `APPLE_ADDRESS`, `sendApple`, `sendNECRepeat` and `decodeNEC`.
- [Arduino-IRremote](../references/Arduino-IRremote/src/IRremote.hpp), IR_SEND_DUTY_CYCLE_PERCENT (30% library default).
