# Coolix

## Overview

**Statefulness:** Stateful. Normal A/C frames carry operating settings. The dedicated off and toggle commands carry partial updates.

The bundled IRremoteESP8266 library identifies this format as `COOLIX`. The relevant implementation entry points are `IRsend::sendCOOLIX`, `IRrecv::decodeCOOLIX`.

## Signal and Timing

- `sendCOOLIX` enables a carrier of 38000 Hz at 50% duty.
- `sendCOOLIX` sends bit 1 as 552 µs mark / 1656 µs space and bit 0 as 552 µs mark / 552 µs space in this data group.
- `sendCOOLIX` also emits protocol-specific pulses outside the generic burst calls: mark 4692 µs, space 4416 µs, mark 552 µs, space 5244 µs, space 100000 µs. Check the sender for loop and branch placement.

## Frame Layout

The library dispatcher reports a default message width of 24 bits.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| address | `0` |
| command | `0` |

- `sendCOOLIX` sends `8` bits from `segment`; bit-order flag `true` is true for MSB first.
- `sendCOOLIX` sends `8` bits from `segment ^ 0xFF`; bit-order flag `true` is true for MSB first.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRCoolixAC` | `setRaw`, `setRawFromCoolix48`, `setTempRaw`, `setTempFRange`, `setTemp`, `setSensorTempRaw`, `setSensorTemp`, `setPower`, `on`, `off`, `setSwing`, `setSwingVStep`, `setSleep`, `setTurbo`, `setLed`, `setClean`, `setZoneFollow`, `setMode`, `setFan` |

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeCoolix, NormalDecodeWithStrict` | value `0x123456`, address `0x0`, command `0x0`, value `0x0`, value `0xFFFFFF` |
| `TestDecodeCoolix, NormalDecodeWithRepeatAndStrict` | value `0x123456` |
| `TestDecodeCoolix, DecodeWithNonStrictSizes` | bits `8`, value `0x12`, bits `32`, value `0x12345678` |
| `TestDecodeCoolix, Decode64BitMessages` | bits `64`, value `0xFFFFFFFFFFFFFFFF` |
| `TestDecodeCoolix, RealCaptureExample` | address `0x0`, command `0x0` |
| `TestDecodeCoolix, Issue1748Example` | address `0x0`, command `0x0` |
| `TestCoolixACClass, Issue722` | address `0x0`, command `0x0` |
| `TestDecodeCoolix, Issue1318_DirectMessage` | address `0x0`, command `0x0` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `CoolixProtocol` | `ZoneFollow1` (1), `Mode` (2), `Temp` (4), `SensorTemp` (5), `Fan` (3), `ZoneFollow2` (1) |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendCOOLIX`.

The generic dispatch enforces at least 1 additional repeat(s) for the integer-payload path when applicable. Individual senders can apply their own sequence.

Integrity field details are unverified unless identified in the frame layout or cited sender.

For test vectors and waveform expectations, see the test cases cited below.

## References

- [ir_Coolix.cpp](../references/IRremoteESP8266/src/ir_Coolix.cpp) (sendCOOLIX, decodeCOOLIX)
- [ir_Coolix.h](../references/IRremoteESP8266/src/ir_Coolix.h) (state fields, constants, and supported models)
- [ir_Coolix_test.cpp](../references/IRremoteESP8266/test/ir_Coolix_test.cpp) (TestDecodeCoolix, NormalDecodeWithStrict, TestDecodeCoolix, NormalDecodeWithRepeatAndStrict, TestDecodeCoolix, DecodeWithNonStrictSizes, TestDecodeCoolix, Decode64BitMessages, TestDecodeCoolix, RealCaptureExample, TestDecodeCoolix, Issue1748Example, TestCoolixACClass, Issue722, TestDecodeCoolix, Issue1318_DirectMessage)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
