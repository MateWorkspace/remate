# LEGO Power Functions

## Overview

**Statefulness:** Stateful. The channel nibble can carry a toggle flag in addition to the mode and command. Preserve the applicable toggle state when building commands.

The bundled IRremoteESP8266 library identifies this format as `LEGOPF`. The relevant implementation entry points are `IRsend::sendLegoPf`, `IRrecv::decodeLegoPf`.

The source identifies LEGO Power Functions IR Receiver.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendLegoPf` | 158 µs | 1026 µs | 158 µs | 553 µs | 158 µs | 263 µs | 158 µs | 1026 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 16 bits.

The four nibbles are channel and control flags, mode, command, and parity. The channel is selected by the low two bits of the first nibble. The Arduino source lists the base modes as extended (0), combo (1), and single output (4), with the low bits of single mode used for output selection.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| address | `((data >> (nbits - 4)) & 0b11) + 1` |
| command | `(data >> 4) & 0xFF` |

- `sendLegoPf` sends `nbits` payload bits from `data`, MSB first.

## Commands and Buttons

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeLegoPf, SyntheticDecode` | value `0x000F`, address `1`, command `0`, value `0x100E`, address `2`, value `0x221E`, address `3`, command `0x21` |
| `TestDecodeLegoPf, SyntheticDecodeWithRepeat` | value `0x330F`, address `4`, command `0x30` |

## Device State

Unknown. The source exposes the captured or transmitted word; a separate device state model is unverified.

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendLegoPf`.

- `sendLegoPf` passes 0 extra repeat(s) to the generic sender for this burst group. The group also has a minimum total duration of `((r < 2) ? 5 : (6 + 2 * channelid)) * kLegoPfMinCommandLength`.
- `sendLegoPf` passes 0 extra repeat(s) to the generic sender for this burst group. The group also has a minimum total duration of 80000 µs.

Calculate parity by XORing `0xF` with the channel-and-flags, mode, and command nibbles. IRremoteESP8266 emits the raw word most significant bit first. The Arduino source describes MSB-first captures but declares an LSB-first flag in its local sender descriptor. The bundled sources therefore do not establish that identical packed words produce identical waveforms in the two library APIs.

For five-frame sending, Arduino schedules repeat starts 110 ms plus 40 ms per zero-based channel index apart. IRremoteESP8266 implements its own channel-scaled initial and later delays.

For test vectors and waveform expectations, see the test cases cited below.

## References

- [Arduino-IRremote ir_Lego.hpp](../references/Arduino-IRremote/src/ir_Lego.hpp) (8884 capture, frame nibbles, parity, mode and repeat constants)

- [ir_Lego.cpp](../references/IRremoteESP8266/src/ir_Lego.cpp) (sendLegoPf, decodeLegoPf)
- [ir_Lego_test.cpp](../references/IRremoteESP8266/test/ir_Lego_test.cpp) (TestDecodeLegoPf, SyntheticDecode, TestDecodeLegoPf, SyntheticDecodeWithRepeat)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
