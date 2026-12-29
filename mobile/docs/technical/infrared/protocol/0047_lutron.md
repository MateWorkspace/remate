# Lutron

## Overview

**Statefulness:** Stateless.

The bundled IRremoteESP8266 library identifies this format as `LUTRON`. The relevant implementation entry points are `IRsend::sendLutron`, `IRrecv::decodeLutron`.

The source identifies Lutron SP-HT remote, Lutron MIR-ITFS remote, Lutron MIR-ITFS-LF remote, Lutron MIR-ITFS-F remote.

## Signal and Timing

Use 40 kHz at 40% duty. Each bit occupies 2,288 µs of steady mark for a 1 or steady space for a 0. Consecutive bits of the same value form a continuous run. The library uses a 150,000 µs inter-frame space, which its source identifies as an implementation choice.

- `sendLutron` enables a carrier of 40000 Hz at 40% duty.
- `sendLutron` also emits protocol-specific pulses outside the generic burst calls: mark 2288 µs, space 2288 µs, space 150000 µs. Check the sender for loop and branch placement.

## Frame Layout

The library dispatcher reports a default message width of 35 bits.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| address | `0` |
| command | `0` |

## Commands and Buttons

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeLutron, SyntheticDecode` | value `0x7F88BD120`, address `0x0`, command `0x0`, value `0x0DEADBEEF`, value `0x0`, value `0x7FFFFFFFF` |
| `TestDecodeLutron, DocumentedExampleFullOff` | value `0x7F88BD120`, address `0x0`, command `0x0` |

## Device State

Unknown. The source exposes the captured or transmitted word; a separate device state model is unverified.

## Encoding and Transmission

Start with an implicit 1 mark, then emit the supplied data word most significant bit first. Send the full waveform again for each repeat.

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendLutron`.

Integrity field details are unverified unless identified in the frame layout or cited sender.

For test vectors and waveform expectations, see the test cases cited below.

## References

- [ir_Lutron.cpp](../references/IRremoteESP8266/src/ir_Lutron.cpp) (sendLutron, decodeLutron)
- [ir_Lutron_test.cpp](../references/IRremoteESP8266/test/ir_Lutron_test.cpp) (TestDecodeLutron, SyntheticDecode, TestDecodeLutron, DocumentedExampleFullOff)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
