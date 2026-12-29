# Marantz RC5x

## Overview

**Statefulness:** Stateful. Track the press toggle between separate presses and preserve it during full-frame repeats.

Marantz RC5x adds a pause after the address and a six-bit command extension to the RC5-style biphase frame. Arduino-IRremote names this variant `MARANTZ`.

## Signal and Timing

36 kHz carrier and 30% Arduino-IRremote default duty. RC5 biphase uses 889 µs per half-bit. `1` is space then mark, and `0` is mark then space. Consecutive halves at the same level may merge into a 1,778 µs interval. Insert 3,556 µs of idle after the address. Arduino-IRremote budgets 37,338 µs for the frame and inserts a repeat delay of approximately 76 ms, giving a nominal period of about 114 ms.

## Frame Layout

20 logical bits, MSB first. Send a fixed start bit `1`, one field bit, one toggle bit, five address bits, the pause, six command bits and six extension bits. The inverted field bit supplies the seventh command bit. The decoder exposes the extension separately. An integrity field is unknown.

## Commands and Buttons

Unknown. The implementation exposes command data without a button map.

## Device State

The transmitter can flip its toggle once per new send call. Full-frame repeats within that call reuse the toggle and the payload. Appliance state fields are unknown.

## Encoding and Transmission

Set `field = 1 ^ ((command >> 6) & 1)`, then pack field, toggle and address after the start bit. After the pause, send the low six command bits and extension. The unit test records address `0x11`, command `0x76`, extension `0x09` and toggle `1` as 19 payload bits `0x31D89` after the start bit. Repeat the entire frame with the same toggle. The source comments report that at least one repeat with the toggle set appears necessary for some Marantz equipment.

## References

- [Arduino-IRremote](../references/Arduino-IRremote/src/ir_RC5_RC6.hpp), `MARANTZ_*`, `sendRC5Marantz` and `decodeRC5`.
- [Arduino-IRremote](../references/Arduino-IRremote/src/IRSend.hpp), `sendBiphaseData`.
- [Arduino-IRremote](../references/Arduino-IRremote/examples/UnitTest/UnitTest.log), Marantz extension and seventh command-bit examples.
- [Arduino-IRremote](../references/Arduino-IRremote/README.md), Marantz send support in the revision notes.
- [Arduino-IRremote](../references/Arduino-IRremote/src/IRremote.hpp), IR_SEND_DUTY_CYCLE_PERCENT (30% library default).
