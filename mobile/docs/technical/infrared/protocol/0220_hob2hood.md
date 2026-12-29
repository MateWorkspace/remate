# Hob2Hood

## Overview

**Statefulness:** Stateless. The documented light and fan actions are independently replayable. Additional state fields are unverified.

The vendored Arduino-IRremote example documents Hob2Hood signals for an AEG/Electrolux hob to control its associated extractor hood. It sends captured timings and recognizes some received commands by an Arduino-IRremote timing hash.

## Signal and Timing

The example uses a 38 kHz carrier and Arduino-IRremote’s default 30% transmit duty. Marks and spaces use integer multiples of 725 µs, from 725 to 3,625 µs. The examples alternate mark and space, start with a mark and end with a mark. Native repeat pattern and interframe gap are unknown.

## Frame Layout

The known frames have 9 to 17 alternating timing entries. Field layout, bit order and integrity fields are unknown. The Arduino-IRremote README classifies the encoding as pulse distance with more than two mark or space length combinations.

## Commands and Buttons

| Command | Timing hash | Mark/space durations in 725 µs units |
| --- | --- | --- |
| Fan speed 1 | `0xE3C01BE2` | `2 2 1 2 3 2 1 2 1 1 1 2 1 3 1` |
| Fan speed 2 | `0xD051C301` | `2 2 1 4 1 3 5 3 3` |
| Fan speed 3 | `0xC22FFFD7` | `1 3 4 4 3 1 1 3 3` |
| Fan speed 4 | `0xB9121B29` | `2 3 2 1 2 3 2 2 1 3 1 1 2` |
| Fan off | `0x055303A3` | `1 2 1 2 3 2 1 2 2 3 1 2 1 1 1` |
| Light on | `0xE208293C` | `1 2 1 1 2 1 1 2 1 1 2 4 1 1 1 1 2` |
| Light off | `0x24ACF947` | `1 2 1 1 1 1 1 3 1 1 1 2 1 2 1 1 1` |

## Device State

The named commands target a fan speed, fan off, or a specific light state. The example provides independent captures for these actions. How the hob chooses a command and whether the signal carries additional state are unknown.

## Encoding and Transmission

Multiply each duration by 725 µs and send the resulting array as alternating mark and space at 38 kHz. The arrays in the source store the number of entries in their first word. Pass only the following durations to `sendRaw_P`. The hash is the receiver’s identifier for the observed timing pattern. The example transmits one frame per call and cycles the commands on a timer for demonstration.

## References

- [Arduino-IRremote](../references/Arduino-IRremote/examples/ReceiveAndSendHob2Hood/ReceiveAndSendHob2Hood.ino), `H2H_*` timings, predefined arrays, receive hash constants and `sendRaw_P` calls.
- [Arduino-IRremote](../references/Arduino-IRremote/README.md#2-encoding-schemes), Hob2Hood encoding description.
- [Arduino-IRremote](../references/Arduino-IRremote/src/IRremote.hpp), IR_SEND_DUTY_CYCLE_PERCENT (30% library default).
