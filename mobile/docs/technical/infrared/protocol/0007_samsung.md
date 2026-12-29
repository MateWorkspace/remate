# Samsung 32-bit

## Overview

**Statefulness:** Stateless.

The `SAMSUNG` protocol is a stateless pulse-distance code used by Samsung TVs. The local support list names BN59-01178B, UA55H6300 and UE40K5510AUXRU. [Samsung 36-bit](0056_samsung36.md) and [Samsung A/C](0046_samsung_ac.md) use other frame layouts.

## Signal and Timing

38,000 Hz at 33% duty in IRremoteESP8266. Leader is mark 4,480 µs, space 4,480 µs. Zero is 560/560 µs and one is 560/1,680 µs. After the 560 µs footer mark, append the greater of 26,880 µs and the remainder of a 108,080 µs frame. Arduino-IRremote schedules full Samsung repeats at 110 ms.

## Frame Layout

The ESP standard encoder constructs four logical bytes `[customer, customer, command, command XOR 0xFF]`, each sent LSB first. Its scalar stores the reversed form of each byte and is sent MSB first. The ESP strict decoder checks both customer equality and command complement. Arduino-IRremote also accepts a full 16-bit address and full 16-bit command, including forms for which those redundancy checks do not hold.

## Commands and Buttons

The ESP test names Samsung TV Power On at customer `0x07`, command `0x99`, scalar `0xE0E09966`. The exact TV model for that capture and other model button dictionaries are unknown. Arduino-IRremote cites the LG 6711R1P071A remote under its distinct `SAMSUNGLG` repeat variant, without a button map.

## Device State

Not applicable.

## Encoding and Transmission

Append all 32 bits, footer mark and gap to the leader. ESP `sendSAMSUNG` retransmits the whole packet `repeat` additional times. Arduino-IRremote's separate `sendSamsungLG` uses a special short repeat. The ESP comment about a Samsung special repeat does not describe what `sendSAMSUNG` emits.

For Power On the logical byte array is `07 07 99 66`, and the transmitted runs are `11100000 11100000 10011001 01100110`. The first frame starts with `[4480, 4480]`, expands the 32 bit pairs, and ends with `[560, 47040]`.

## References

- [IRremoteESP8266 2.9.0](../references/IRremoteESP8266/SupportedProtocols.md) — `SupportedProtocols.md`, Samsung row.
- [IRremoteESP8266 2.9.0](../references/IRremoteESP8266/src/ir_Samsung.cpp) — `src/ir_Samsung.cpp`, `sendSAMSUNG`, `encodeSAMSUNG` and `decodeSAMSUNG`.
- [IRremoteESP8266 2.9.0](../references/IRremoteESP8266/test/ir_Samsung_test.cpp) — `test/ir_Samsung_test.cpp`, `TestSendSamsung.SendDataOnly`, `SendWithRepeats` and `DecodeGlobalCacheExample`.
- [Arduino-IRremote 4.7.1](../references/Arduino-IRremote/src/ir_Samsung.hpp) — `src/ir_Samsung.hpp`, `SamsungProtocolConstants`, `sendSamsungLG` and 16-bit address/command APIs.
