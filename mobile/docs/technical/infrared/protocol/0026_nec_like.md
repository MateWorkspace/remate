# NEC-like

## Overview

**Statefulness:** Stateless.

IRremoteESP8266 uses `NEC_LIKE` as a fallback decode label for a 32-bit NEC-shaped frame that passes relaxed matching after failing the normal strict NEC check. The raw send dispatcher routes this label to `sendNEC`. The label can encompass several appliances or layouts. Some packets may match Arduino-IRremote's ONKYO, Apple or other NEC-family classifications, which each apply their own checks.

## Signal and Timing

See [NEC](0003_nec.md) for the IRremoteESP8266 timing profile. It is 38,000 Hz at 33%, leader 8,960/4,480 µs, zero 560/560 µs, one 560/1,680 µs, footer 560 µs mark. The gap is at least 22,400 µs and fills out 108,080 µs total.

## Frame Layout

The generic fallback preserves the entire received 32-bit value. It has no additional checksum requirement. Relaxed matching accepts values that violate the complement rule. Actual address, command and integrity boundaries depend on the original protocol.

## Commands and Buttons

Unknown. A NEC-like fallback by itself establishes no button meanings. Preserve the observed raw payload and attached model or button metadata from the capture.

## Device State

Unknown for an arbitrary capture.

## Encoding and Transmission

Send the observed scalar MSB first after the leader, then the footer and calculated gap. Using the dispatcher with positive repeat count appends NEC's short repeats. A device-specific repeat pattern is unknown for an arbitrary fallback.

For a synthetic vector, scalar `0x00000000` consists of 32 zero symbols and fails strict NEC complement validation. Its first frame is `[8960, 4480]`, 32 copies of `[560, 560]`, then `[560, 58240]`.

## References

- [IRremoteESP8266 2.9.0](../references/IRremoteESP8266/src/IRrecv.cpp) — `src/IRrecv.cpp`, `IRrecv::decode`, relaxed NEC fallback.
- [IRremoteESP8266 2.9.0](../references/IRremoteESP8266/src/IRsend.cpp) — `src/IRsend.cpp`, `IRsend::send`, `NEC_LIKE` case.
- [IRremoteESP8266 2.9.0](../references/IRremoteESP8266/src/ir_NEC.cpp) — `src/ir_NEC.cpp`, `sendNEC` and `decodeNEC`.
- [Arduino-IRremote 4.7.1](../references/Arduino-IRremote/src/ir_NEC.hpp) — `src/ir_NEC.hpp`, `decodeNEC` and ONKYO and Apple classifications.
