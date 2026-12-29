# Arris

## Overview

**Statefulness:** Stateful. A command uses distinct button-press and button-release messages. Track the button lifecycle when sending them.

The bundled IRremoteESP8266 library identifies this format as `ARRIS`. The relevant implementation entry points are `IRsend::sendArris`, `IRrecv::decodeArris`.

The source identifies Arris VIP1113M Set-top box, Arris 120A V1.0 A18 remote.

## Signal and Timing

Use a 38 kHz carrier at 50% duty. Send a 2,560 µs mark, a 1,920 µs space, and a 640 µs mark. Use G. E. Thomas Manchester encoding with 320 µs half-bits for the payload, most significant bit first. The sender adds 77,184 µs of gap after the payload.

## Frame Layout

The library dispatcher reports a default message width of 32 bits.

The encoder starts at `0x10000000`, sets the release bit at index 23, places the 19-bit command at indices 22 through 4, and puts the checksum in the low four bits.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| address | `static_cast<bool>(GETBIT32(data, kArrisReleaseBit))` |
| command | `GETBITS32(data, kArrisChecksumSize, kArrisCommandSize)` |

## Commands and Buttons

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeArris, RealExample` | value `0x1000085E`, address `0x0`, command `0x85`, value `0x1080695D`, address `0x1`, command `0x695` |
| `TestDecodeArris, SyntheticExample` | value `0x1000085E`, address `0x0`, command `0x85`, value `0x1080695D`, address `0x1`, command `0x695` |

## Device State

The release bit describes the remote button action. Zero means press and one means release. The decoder exposes this bit through its address output.

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendArris`.

Sum all nibbles of the assembled word with the low checksum nibble cleared, then put the low four bits of that sum in the checksum field. The source also provides `toggleArrisRelease`, which XORs `0x800008` to flip the release state and adjust the checksum. Requested repeats replay the whole frame.

For test vectors and waveform expectations, see the test cases cited below.

## References

- [ir_Arris.cpp](../references/IRremoteESP8266/src/ir_Arris.cpp) (sendArris, decodeArris)
- [ir_Arris_test.cpp](../references/IRremoteESP8266/test/ir_Arris_test.cpp) (TestDecodeArris, RealExample, TestDecodeArris, SyntheticExample)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
