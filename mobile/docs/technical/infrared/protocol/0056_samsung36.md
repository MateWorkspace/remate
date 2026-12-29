# Samsung 36-bit

## Overview

**Statefulness:** Stateless.

IRremoteESP8266 `SAMSUNG36` is a stateless two-block command encoding used by Samsung AH59-02692E and AK59-00167A remotes and the HW-J551 soundbar. Arduino-IRremote's Samsung 32- and 48-bit senders are separate formats.

## Signal and Timing

38,000 Hz with `kDutyDefault` (50%). Leader is mark 4,515 µs and space 4,438 µs. Each bit has a 512 µs mark and a space of 490 µs for zero or 1,468 µs for one. The first block stops with `[512, 4438]` and the second with `[512, 26880]`. The final gap is an estimate in the source.

## Frame Layout

Send a 16-bit upper field and a 20-bit lower field, each MSB first. The decoder returns the first block as address and the second as command. The source encodes no checksum and defines no subfields inside those values.

## Commands and Buttons

Unknown. The test capture and generated test messages establish raw values, and the support list identifies three models without assigning button meanings.

## Device State

Not applicable.

## Encoding and Transmission

Emit the leader, high 16 bits, first stop and gap, low 20 bits with no additional leader, then the final stop and gap. An optional repeat re-emits both blocks with the leader. In the ESP send test, scalar `0x0400E00FF` gives block one `0x0400` as 16 bits, then block two `0xE00FF` as 20 bits. Preserve the leading zero nibble of the total 36-bit message.

## References

- [IRremoteESP8266 2.9.0](../references/IRremoteESP8266/SupportedProtocols.md) — `SupportedProtocols.md`, Samsung row, SAMSUNG36 entries.
- [IRremoteESP8266 2.9.0](../references/IRremoteESP8266/src/ir_Samsung.cpp) — `src/ir_Samsung.cpp`, `sendSamsung36` and `decodeSamsung36`.
- [IRremoteESP8266 2.9.0](../references/IRremoteESP8266/src/IRsend.h) — `src/IRsend.h`, `kDutyDefault`.
- [IRremoteESP8266 2.9.0](../references/IRremoteESP8266/test/ir_Samsung_test.cpp) — `test/ir_Samsung_test.cpp`, `TestSendSamsung36.SendDataOnly`, `SendWithRepeats` and `TestDecodeSamsung36.RealExample`.
