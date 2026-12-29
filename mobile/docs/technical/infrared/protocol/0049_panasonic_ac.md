# Panasonic A/C

## Overview

**Statefulness:** Stateful.

IRremoteESP8266 `PANASONIC_AC` is Panasonic's 216-bit HVAC state protocol, with a 128-bit captured form. The implementation defines LKE, NKE, DKE, JKE, CKP and RKR model profiles. DKE covers DKW and PKR series and A75C2616-1, A75C3704 and PN1122V remotes. JKE covers CS-YW9MKD and A75C3747, CKP includes CS-ME10/12/14CKPG and A75C2311, and RKR covers CS-Z9RKR, CS-Z24RKR and A75C4762. The support list labels CS-E7PKR as DKE/2, while the enum assigns 2 to NKE and 3 to DKE. Its exact profile is unverified.

## Signal and Timing

36,700 Hz and 50% duty. Every section has a 3456/1728 µs leader, then each bit is a 432 µs mark followed by a 432 µs space for zero or 1296 µs for one. A 432 µs stop mark ends the section. The first gap is 10,000 µs and the final gap is 100,000 µs, an estimate in the sender. Receive tolerance is 40% with zero mark compensation in the matching function.

## Frame Layout

The 27-byte main frame splits into 8- and 19-byte sections. The 16-byte alternate frame splits into two eight-byte sections. Send bytes by ascending index and bits LSB first. Both sections start with `02 20`, followed by `E0 04` in the standard reset. Byte 26 (15 in the short form) is the checksum of all preceding bytes plus `0xF4`, modulo 256. Unknown bits are retained from the captured or template state.

## Commands and Buttons

Settings are normally carried in the full state. For CKP power, setting byte 13 bit 0 requests a toggle of the current physical power and clearing it retains the current power. Other profiles use that bit for absolute power. Cancel On Timer and Cancel Off Timer each clear the relevant flag and time. The CKP test records an Odour Wash action in the 16-byte form: `02 20 E0 04 00 00 00 06 | 02 20 E0 04 80 9B 32 53`. The short form's individual field meanings are unknown.

## Device State

All fields below use zero-based byte and bit indexing. Reset selects the JKE-shaped template and stores a desired temperature of 25°C, while its initial temperature field is zero.

| State | Field and valid values |
| --- | --- |
| Power, On Timer enable, Off Timer enable | Byte 13 bits 0, 1, 2 respectively. |
| Mode | Byte 13 bits 4–6. Auto/dry/cool/heat/fan = `0/2/3/4/6`. Invalid selects auto. Fan mode inserts 27°C when selected and the class restores the saved temperature on a normal mode change. |
| Temperature | Byte 14 bits 1–5. Integer Celsius `16–30`, clamped. |
| Vertical swing | Byte 16 low nibble. Highest to lowest `1–5`, auto `0xF`. Other values clamp to `1–5`. |
| Fan | Byte 16 high nibble. Add 3 to requested code `0–4` (min to max) or `7` (auto). Invalid selects auto. |
| Horizontal swing | Byte 17 low nibble. DKE/RKR allow middle `6`, full left `9`, left `A`, right `B`, full right `C`, auto `D`. NKE/LKE use middle. JKE/CKP ignore changes. |
| Quiet and Powerful | Byte 21 bits 0 and 5 respectively, swapped on CKP/RKR. Enabling either clears the other. |
| Ion filter | Byte 22 bit 0, DKE. |
| Clock and On Timer | 11-bit times. Low byte at 24 or 18 respectively, upper three bits in low bits of the following byte. |
| Off Timer | Low four bits at byte 19 bits 4–7, upper seven bits at byte 20 bits 0–6. |

Time values are minutes after midnight up to 1439. Timers round down to the nearest ten minutes. The library preserves raw `0x600` as a special time on encode and reads it back as zero. The timer positions share bytes, so update only their specified masks.

## Encoding and Transmission

Start with the following template (checksum placeholder at the end), and select model before writing mutable fields:

```text
02 20 E0 04 00 00 00 06 02 20 E0 04 00 00 00 80 00 00
00 0E E0 00 00 81 00 00 00
```

Model selection clears byte 13 low nibble, byte 17 and byte 25, clears bit 4 of byte 21, and sets byte 23 to `0x81`. LKE adds byte 13 bit 1 and sets byte 17 to `0x06`. NKE sets byte 17 to `0x06`. DKE sets byte 23 to `0x01`, byte 25 to `0x06`, and restores horizontal position. CKP sets byte 21 bit 4 and byte 23 to `0x01`. RKR sets byte 13 bit 3 and byte 23 to `0x89`. JKE uses the common cleared values. Compute the checksum after all changes, then emit the two complete sections. Requested repeats transmit the entire pair again, with no extra repeat by default.

The golden send test uses `02 20 E0 04 00 00 00 06 | 02 20 E0 04 00 30 32 80 AF 00 00 06 60 00 00 80 00 06 83`. The first section begins with `[3456,1728]`, its first byte `02` starts with zero, one then six zeros, and the section ends with `[432,10000]`. The second expands identically and ends with `[432,100000]`.

## References

- [IRremoteESP8266 2.9.0](../references/IRremoteESP8266/SupportedProtocols.md) — `SupportedProtocols.md`, Panasonic row and reported model names.
- [IRremoteESP8266 2.9.0](../references/IRremoteESP8266/src/IRsend.h) — `src/IRsend.h`, `kDefaultMessageGap` and `panasonic_ac_remote_model_t`.
- [IRremoteESP8266 2.9.0](../references/IRremoteESP8266/src/ir_Panasonic.h) — `src/ir_Panasonic.h`, `kPanasonicKnownGoodState` and state constants.
- [IRremoteESP8266 2.9.0](../references/IRremoteESP8266/src/ir_Panasonic.cpp) — `src/ir_Panasonic.cpp`, `sendPanasonicAC`, `decodePanasonicAC` and `IRPanasonicAc`.
- [IRremoteESP8266 2.9.0](../references/IRremoteESP8266/test/ir_Panasonic_test.cpp) — `test/ir_Panasonic_test.cpp`, `TestSendPanasonicAC.SendDataOnly`, `TestDecodePanasonicAC.RealExampleOfShortMessage` and `CkpModelSpecifics`.
