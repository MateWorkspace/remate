# Goodweather

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `GOODWEATHER`. The relevant implementation entry points are `IRsend::sendGoodweather`, `IRrecv::decodeGoodweather`.

The source identifies Goodweather ZH/JT-03 remote.

## Signal and Timing

- `sendGoodweather` enables a carrier of 38000 Hz at 50% duty.
- `sendGoodweather` sends bit 1 as 580 µs mark / 580 µs space and bit 0 as 580 µs mark / 1860 µs space in this data group.
- `sendGoodweather` also emits protocol-specific pulses outside the generic burst calls: mark 6820 µs, space 6820 µs, mark 580 µs, space 100000 µs. Check the sender for loop and branch placement.

## Frame Layout

The library dispatcher reports a default message width of 48 bits.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| address | `0` |
| command | `0` |

- `sendGoodweather` sends `16` bits from `chunk`; bit-order flag `false` is true for MSB first.

In `GoodweatherProtocol` byte 1, the source lists these low-to-high bit fields: `Light` 0, `Turbo` 3.

In `GoodweatherProtocol` byte 2, the source lists these low-to-high bit fields: `Command` 0–3.

In `GoodweatherProtocol` byte 3, the source lists these low-to-high bit fields: `Sleep` 0, `Power` 1, `Swing` 2–3, `AirFlow` 4, `Fan` 5–6.

In `GoodweatherProtocol` byte 4, the source lists these low-to-high bit fields: `Temp` 0–3, `Mode` 5–7.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRGoodweatherAc` | `setRaw`, `on`, `off`, `setPower`, `setTemp`, `setFan`, `setMode`, `setLight`, `setSleep`, `setTurbo`, `setSwing`, `setCommand` |

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeGoodweather, SyntheticDecode` | value `0x1234567890AB`, address `0x0`, command `0x0`, value `0xD5276A030000` |
| `TestDecodeGoodweather, RealExampleDecode` | value `0xD52462000000`, address `0x0`, command `0x0`, value `0xD52668000000`, value `0xD5266A000000`, value `0xD5286A020000`, value `0xD5276A030000`, value `0xD52666040000` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `GoodweatherProtocol` | `Light` (1), `Turbo` (1), `Command` (4), `Sleep` (1), `Power` (1), `Swing` (2), `AirFlow` (1), `Fan` (2), `Temp` (4), `Mode` (3) |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendGoodweather`.

Integrity field details are unverified unless identified in the frame layout or cited sender.

For test vectors and waveform expectations, see the test cases cited below.

## References

- [ir_Goodweather.cpp](../references/IRremoteESP8266/src/ir_Goodweather.cpp) (sendGoodweather, decodeGoodweather)
- [ir_Goodweather.h](../references/IRremoteESP8266/src/ir_Goodweather.h) (state fields, constants, and supported models)
- [ir_Goodweather_test.cpp](../references/IRremoteESP8266/test/ir_Goodweather_test.cpp) (TestDecodeGoodweather, SyntheticDecode, TestDecodeGoodweather, RealExampleDecode)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
