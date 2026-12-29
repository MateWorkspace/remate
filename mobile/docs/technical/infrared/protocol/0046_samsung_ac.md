# Samsung A/C

## Overview

**Statefulness:** Stateful. Normal and extended frames carry operating settings. The source also provides dedicated power actions.

IRremoteESP8266's `SAMSUNG_AC` HVAC family uses 14-byte standard and 21-byte extended frames. The support list names air conditioners AR09FSSDAWKNFA, AR09HSFSBWKN, AR12HSSDBWKNEU, AR12KSFPEWQNET, AR12NXCXAWKXEU and AR12TXEAAWKNEU, and remotes DB93-14195A and DB96-24901C. The class has no per-model selector. Feature coverage on individual models is unknown unless shown in a capture.

## Signal and Timing

38,000 Hz, 50% duty. Once per frame, emit mark 690 µs then space 17,844 µs. Every 7-byte section uses a 3086/8864 µs leader, then a 586 µs mark plus 436 µs space for zero or 1432 µs for one. Every section ends with a 586 µs mark. The following gap is 2886 µs between sections and 100,000 µs after the last section. The final gap is a library estimate.

## Frame Layout

Send bytes in ascending order and bits LSB first. A standard frame has two seven-byte sections. An extended frame inserts its timing/power section between the standard sections, placing standard bytes 7–13 at extended bytes 14–20. Each section carries one checksum across the high nibble of its second byte and the low nibble of its third. The checksum is `popcount(non-checksum bits of this seven-byte section) XOR 0xFF`. Store the low checksum nibble in the high nibble of the second byte, and the high checksum nibble in the low nibble of the third.

## Commands and Buttons

Power On/Off normally use an extended state update when the desired power changes. The class also supplies fixed extended `sendOn` and `sendOff` records for captured power actions. Beep and Clean are toggle requests. Display enable, Ion, Quiet, Powerful, Breeze/WindFree and Econo use the state fields below.

## Device State

Indices refer to the 14-byte standard frame unless marked extended.

| Request | Encoding and behavior |
| --- | --- |
| Power | Duplicate in bits 4–5 of bytes 6 and 13. Use `3` for on, `0` for off. |
| Temperature | Byte 11 high nibble. Celsius minus 16, clamped to 16–30°C. |
| Mode and fan | Byte 12 bits 4–6, auto/cool/dry/fan/heat = `0/1/2/3/4`; invalid becomes auto. Bits 1–3 fan auto/low/medium/high/turbo = `0/2/4/5/7` for non-auto modes. Auto mode uses fan code `6`, and setters ignore combinations invalid for the mode. |
| Swing | Byte 9 bits 4–6. Vertical `2`, horizontal `3`, both `4`, off `7`. |
| Quiet | Byte 5 bit 5. Enabling it requests auto fan and clears Powerful. |
| Powerful, Breeze, Econo | Byte 10 bits 1–3, codes `3/5/7`, clear `0`. Powerful requests turbo and disables Quiet, Breeze requests auto fan with vertical swing disabled, and Econo requests auto fan with vertical swing enabled. The mode-specific fan rules still apply. |
| Display and Ion | Byte 10 bit 4 and byte 11 bit 0 respectively. |
| Clean and Beep toggles | Clean uses byte 10 bit 7 together with byte 11 bit 1. Beep uses byte 13 bit 2. |
| Extended On Timer | Byte 10 bits 4–6 store 10-minute units, bit 7 stores hour bit 0, byte 11 low nibble holds higher hour bits. Byte 12 bit 1 enables the timer and bit 4 represents 24 hours. |
| Extended Off Timer | Byte 9 bits 4–6 store 10-minute units, bit 7 stores hour bit 0, byte 10 low nibble holds higher hour bits. Byte 12 bit 2 enables the timer and bit 0 represents 24 hours. |
| Extended Sleep | Shares the Off Timer and sets byte 5 bit 4 and byte 12 bit 3. Active Sleep cancels On Timer. Setting an active On or Off Timer clears Sleep. |

Timers are durations from 0 to 1440 minutes, clamped and rounded down in 10-minute increments. Zero disables. For 24 hours set the day bit with zero hours and minute fields. Unassigned fields retain their template values.

## Encoding and Transmission

The regular template is `02 92 0F 00 00 00 F0 | 01 02 AE 71 00 15 F0` before fixing the checksum, with initial power on and timers off. The default first send is extended. Subsequent `send` calls select extended if power, timer duration or Sleep changed. To build the extended form, insert `01 D2 0F 00 00 00 00` before the second standard section, encode timer fields and refresh section checksums. The fixed Power On record uses first section `02 92 0F 00 00 00 F0`, the same middle section, and final section `01 E2 FE 71 80 11 F0`. Power Off uses first `02 B2 0F 00 00 00 C0`, the same middle, and last `01 02 FF 71 80 11 C0`.

The regular golden vector is `02 92 0F 00 00 00 F0 | 01 02 AF 71 00 15 F0`. For its first section the non-checksum bits have popcount 6, so the check byte is `0xF9`, yielding checksum nibbles in bytes `92 0F`. Emit the outer leader once, then the section leader, payload bits and footer/gap for each section. The default sends once. Requested repeats send the entire frame again.

## References

- [IRremoteESP8266 2.9.0](../references/IRremoteESP8266/SupportedProtocols.md) — `SupportedProtocols.md`, Samsung A/C rows.
- [IRremoteESP8266 2.9.0](../references/IRremoteESP8266/src/ir_Samsung.h) — `src/ir_Samsung.h`, `SamsungProtocol` and A/C constants.
- [IRremoteESP8266 2.9.0](../references/IRremoteESP8266/src/ir_Samsung.cpp) — `src/ir_Samsung.cpp`, `sendSamsungAC`, `calcSectionChecksum`, `sendExtended`, `sendOn`, `sendOff` and state/timer setters.
- [IRremoteESP8266 2.9.0](../references/IRremoteESP8266/test/ir_Samsung_test.cpp) — `test/ir_Samsung_test.cpp`, `TestSendSamsungAC.SendDataOnly`, `SendExtendedData`, labeled power captures, `SectionChecksums` and `Timers`.
