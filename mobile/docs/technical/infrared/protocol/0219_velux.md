# Velux

## Overview

**Statefulness:** Stateless.

Arduino-IRremote includes a send-only implementation for Velux motorized window controls. It accepts either the motor command and addressing fields or a prepacked raw word.

## Signal and Timing

The sender sets a 30 kHz carrier with the 30% Arduino-IRremote default duty. It sends no header. The 1,700 µs symbols are `0` as 425 µs mark / 1,275 µs space and `1` as 1,275 µs mark / 425 µs space. The source describes a nominal 39,525 µs frame with a terminal 425 µs mark. The current shared sender adds a 1,275 µs stop mark because the data spaces differ and `SUPPRESS_STOP_BIT` is unset. Wire equivalence to the described nominal frame is unverified.

## Frame Layout

The sender emits 24 bits, MSB first, packed as shown below. Use this field map for the vendored encoder.

| Bits | Meaning |
| --- | --- |
| 23–21 | Stop, direction and automatic flags |
| 20–18 | Motor selection mask |
| 17–14 | Motor set |
| 13–4 | 10-bit device security code |
| 3–0 | Checksum nibble |

## Commands and Buttons

`0x1` is automatic up, `0x3` is automatic down, and `0x5` is stop. The motor mask is `1`, `2`, or `4` for motors 1, 2, or 3, and `7` selects all motors. Motor set `0` selects all sets and `1`–`10` select individual sets.

## Device State

The frame selects a direction or stop action and target motor set. Position, current direction and other device state are not reported.

## Encoding and Transmission

Compute the checksum as `base ^ motor_set ^ motor_xor`. For automatic up, automatic down and stop, the base is `0x8`, `0xD` and `0x2`, respectively. The motor XOR is `0x5` for motor 2, `0xF` for motor 3, and zero for other masks handled by the library. The source table independently gives different all-motor checksum values, so that case is unverified. Pack `(command << 21) | (motor_mask << 18) | (motor_set << 14) | (security_code << 4) | checksum`. The sender emits one full copy, waits 27 ms, emits a second, then waits 100 ms before any further pair. The source labels that last gap an estimate.

## References

- [Arduino-IRremote](../references/Arduino-IRremote/src/ir_Others.hpp), VELUX block, `VeluxProtocolConstants` and `sendVelux`.
- [Arduino-IRremote](../references/Arduino-IRremote/src/IRSend.hpp), `sendPulseDistanceWidthData` and its stop-mark condition.
- [Arduino-IRremote](../references/Arduino-IRremote/src/IRremote.hpp), IR_SEND_DUTY_CYCLE_PERCENT (30% library default).
