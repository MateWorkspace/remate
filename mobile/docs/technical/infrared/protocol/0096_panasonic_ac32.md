# Panasonic A/C 32

## Overview

**Statefulness:** Stateful. Long frames carry operating settings and short frames can carry individual actions. Power is a toggle.

IRremoteESP8266 `PANASONIC_AC32` is the repeated-byte HVAC framing listed for Panasonic CS-E9CKP and remote A75C2295. It has 32-bit full-state and 16-bit short payloads. The [Panasonic A/C](0049_panasonic_ac.md) CKP model profile uses a different representation.

## Signal and Timing

36,700 Hz and 50% duty. Each data block starts with mark 3543 µs and space 3450 µs. Each bit is a 920 µs mark followed by 828 µs space for zero or 2575 µs for one. Blocks have no independent trailing mark or gap. Each section ends with `[3543, 3450, 920, 13946]`.

## Frame Layout

A long message splits the 32-bit raw state into two 16-bit sections, high half first. In each section, transmit the low byte twice, then the high byte twice, all LSB first. Send this 32-bit expanded block twice, each time with its own leader. For a short message, send one expanded section with three identical blocks. Strict receive checks matching byte copies and block copies. There is no independent checksum.

## Commands and Buttons

The full-state format carries power toggle, setpoint, mode, fan, and both swing settings. The power toggle depends on the device's current state. A short capture described by the source as quiet/powerful has raw value `0x3586`, but the separate button semantics and short-state fields are unknown.

## Device State

In the 32-bit raw value, byte 0 is least significant.

| Field | Bits | Values |
| --- | --- | --- |
| Horizontal swing | Byte 0 bit 3 | Boolean. |
| Vertical swing | Byte 0 bits 4–6 | Highest to lowest `1–5`, auto `7`. Out-of-range settings clamp to `1–5` unless auto. |
| Signature | Byte 0 bit 7; byte 1 | Bit 7 appears set and byte 1 appears fixed to `0x36`. |
| Temperature | Byte 2 bits 0–3 | `degrees C - 15`, clamped to 16–30°C. |
| Fan | Byte 2 bits 4–7 | Min/low/medium/high/max `2/3/4/5/6`, auto `15`, fallback auto. |
| Mode | Byte 3 bits 0–2 | Fan/cool/dry/heat/auto `1/2/3/4/6`, fallback auto. |
| Power toggle | Byte 3 bit 3 | `0` toggles and `1` preserves power. |
| Other | Byte 0 bits 0–2; byte 3 bits 4–7 | Unknown. Preserve the template or captured bits. |

Reset `0x0AF136FC` means cool, 16°C, auto fan, auto vertical swing, horizontal swing enabled and power unchanged.

## Encoding and Transmission

Mutate the template's logical state fields and select whether a power toggle is needed. Expand each section into duplicated bytes, emit each block including the leader, and then the section trailer. The optional repeat repeats the entire long or short burst. Class `IRPanasonicAc32::send` uses a long message and zero repeats by default.

The golden long test uses `0x0DF236FC`. The first section repeats `F2 F2 0D 0D` twice and the second repeats `FC FC 36 36` twice. Each hex byte in that listing is transmitted LSB first. The golden short test uses `0x3586`: transmit `86 86 35 35` three times, each block led by `[3543,3450]`, then finish with the section trailer.

## References

- [IRremoteESP8266 2.9.0](../references/IRremoteESP8266/SupportedProtocols.md) — `SupportedProtocols.md`, Panasonic A/C 32 model entries.
- [IRremoteESP8266 2.9.0](../references/IRremoteESP8266/src/ir_Panasonic.h) — `src/ir_Panasonic.h`, `PanasonicAc32Protocol`, mode and fan constants, and `kPanasonicAc32KnownGood`.
- [IRremoteESP8266 2.9.0](../references/IRremoteESP8266/src/ir_Panasonic.cpp) — `src/ir_Panasonic.cpp`, `sendPanasonicAC32`, `decodePanasonicAC32` and `IRPanasonicAc32`.
- [IRremoteESP8266 2.9.0](../references/IRremoteESP8266/test/ir_Panasonic_test.cpp) — `test/ir_Panasonic_test.cpp`, `TestDecodePanasonicAC32.SyntheticMessage`, `SyntheticShortMessage` and the short capture.
