# Panasonic

## Overview

**Statefulness:** Stateless.

IRremoteESP8266 `PANASONIC` carries discrete consumer electronics commands, including Panasonic TV frames. It supports a common 48-bit variant and a captured 40-bit variant. Arduino-IRremote supports 48-bit Panasonic as a Kaseikyo vendor profile. Panasonic air conditioners have separate [Panasonic A/C](0049_panasonic_ac.md) and [Panasonic A/C 32](0096_panasonic_ac32.md) layouts.

## Signal and Timing

IRremoteESP8266's sender uses 36,700 Hz, 50% duty. The mark/space pairs in microseconds are header 3456/1728, zero 432/432 and one 432/1296. Each frame ends with a 432 µs mark, then silence at least 74,736 µs and long enough to reach 163,296 µs elapsed. Repeat whole frames. Arduino-IRremote uses a 37,000 Hz carrier, the same nominal pulse pairs and a 130 ms repeat period.

## Frame Layout

The ESP 48-bit scalar contains manufacturer (16 bits, Panasonic `0x4004`), device (8), subdevice (8), function (8), and XOR (8), all serialized MSB first in that representation. XOR is `device XOR subdevice XOR function`. The Arduino Panasonic structured API uses Kaseikyo's LSB-first vendor ID `0x2002`, a four-bit vendor parity nibble (XOR all four vendor nibbles), 12-bit address, eight-bit command, and eight-bit parity (XOR the packed address/parity bytes and command byte). The chosen API controls packing.

The ESP strict 40-bit profile uses an eight-bit manufacturer `0x34` followed by four bytes. The final byte equals XOR of the preceding two bytes. The first post-manufacturer byte does not participate in that check and its meaning is unknown.

## Commands and Buttons

The 40-bit test identifies a capture labeled `night ch3`, scalar `0x344A907CEC`. The device, remote and user-visible meaning are unknown. The 48-bit support row identifies Panasonic TVs without a per-model button list.

## Device State

Not applicable.

## Encoding and Transmission

Construct the selected scalar and send it through `sendPanasonic64` with its exact bit length. The deprecated `sendPanasonic` joins a manufacturer argument above 32 data bits. In the 40-bit variant send the entire 40-bit scalar and preserve the unchecked byte.

The capture and synthetic 40-bit tests use `0x344A90FC6C`, whose XOR is `0x90 XOR 0xFC = 0x6C`. To reproduce its nominal frame, emit the header, the 40 bits of `34 4A 90 FC 6C` MSB first, then the footer and calculated gap. The capture test replays a raw measured trace at 38 kHz, while the library's nominal synthetic encoder uses 36.7 kHz.

## References

- [IRremoteESP8266 2.9.0](../references/IRremoteESP8266/SupportedProtocols.md) — `SupportedProtocols.md`, Panasonic row.
- [IRremoteESP8266 2.9.0](../references/IRremoteESP8266/src/ir_Panasonic.cpp) — `src/ir_Panasonic.cpp`, `sendPanasonic64`, `encodePanasonic` and `decodePanasonic`.
- [IRremoteESP8266 2.9.0](../references/IRremoteESP8266/src/ir_Panasonic.h) — `src/ir_Panasonic.h`, `kPanasonicFreq`.
- [IRremoteESP8266 2.9.0](../references/IRremoteESP8266/test/ir_Panasonic_test.cpp) — `test/ir_Panasonic_test.cpp`, `RealPanasonic40BitMesg` and `SynthticPanasonic40BitMesg`.
- [Arduino-IRremote 4.7.1](../references/Arduino-IRremote/src/ir_Kaseikyo.hpp) — `src/ir_Kaseikyo.hpp`, `sendPanasonic` and `sendKaseikyo`.
