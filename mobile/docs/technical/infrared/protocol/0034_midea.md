# Midea

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `MIDEA`. The relevant implementation entry points are `IRsend::sendMidea`, `IRrecv::decodeMidea`.

The source identifies Pioneer System RYBO12GMFILCAD A/C (12K BTU), Pioneer System RUBO18GMFILCAD A/C (18K BTU), Pioneer System WS012GMFI22HLD A/C (12K BTU), Pioneer System WS018GMFI22HLD A/C (12K BTU), Pioneer System UB018GMFILCFHD A/C (12K BTU), Pioneer System RG66B6(B)/BGEFU1 remote, Comfee MPD1-12CRN7 A/C, Kaysun Casual CF A/C, Keystone RG57H4(B)BGEF remote, MrCool RG57A6/BGEFU1 remote, Danby DAC080BGUWDB, Danby DAC100BGUWDB, Danby DAC120BGUWDB, Danby R09C/BCGE remote, Trotec TROTEC PAC 2100 X, Trotec TROTEC PAC 3900 X, Trotec RG57H(B)/BGE remote, Trotec RG57H3(B)/BGCEF-M remote, Lennox RG57A6/BGEFU1 remote, Lennox MWMA009S4-3P A/C, Lennox MWMA012S4-3P A/C, Lennox MCFA indoor split A/C, Lennox MCFB indoor split A/C, Lennox MMDA indoor split A/C, Lennox MMDB indoor split A/C, Lennox MWMA indoor split A/C, Lennox MWMB indoor split A/C, Lennox M22A indoor split A/C, Lennox M33A indoor split A/C, Lennox M33B indoor split A/C.

## Signal and Timing

- `sendMidea` enables a carrier of 38000 Hz at 50% duty.
- `sendMidea` sends bit 1 as 560 µs mark / 1680 µs space and bit 0 as 560 µs mark / 560 µs space in this data group.
- `sendMidea` also emits protocol-specific pulses outside the generic burst calls: mark 4480 µs, space 4480 µs, mark 560 µs, space 5600 µs, space 100000 µs. Check the sender for loop and branch placement.

## Frame Layout

The library dispatcher reports a default message width of 48 bits.

The decoder derives these fields from the received data word or local decoded fields:

| Field | Decoder expression |
| --- | --- |
| address | `0` |
| command | `0` |

- `sendMidea` sends `8` bits from `segment`; bit-order flag `true` is true for MSB first.

In `MideaProtocol` byte 1, the source lists these low-to-high bit fields: `SensorTemp` 0–6, `disableSensor` 7.

In `MideaProtocol` byte 2, the source lists these low-to-high bit fields: `OffTimer` 1–6, `BeepDisable` 7.

In `MideaProtocol` byte 3, the source lists these low-to-high bit fields: `Temp` 0–4, `useFahrenheit` 5.

In `MideaProtocol` byte 4, the source lists these low-to-high bit fields: `Mode` 0–2, `Fan` 3–4, `Sleep` 6, `Power` 7.

In `MideaProtocol` byte 5, the source lists these low-to-high bit fields: `Type` 0–2, `Header` 3–7.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRMideaAC` | `setRaw`, `on`, `off`, `setPower`, `setUseCelsius`, `setTemp`, `setSensorTemp`, `setEnableSensorTemp`, `setFan`, `setMode`, `setSleep`, `setSwingVToggle`, `setSwingVStep`, `setEconoToggle`, `setTurboToggle`, `setLightToggle`, `setCleanToggle`, `setQuiet`, `setType`, `setOnTimer`, `setOffTimer` |

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeMidea, NormalDecodeWithStrict` | value `0x1234567890DF`, address `0x0`, command `0x0`, value `0x0`, value `0xFFFFFFFFFFA0`, value `0xA18263FFFF6E` |
| `TestDecodeMidea, NormalDecodeWithRepeatAndStrict` | value `0xA18263FFFF6E` |
| `TestDecodeMidea, DecodeWithNonStrictSizes` | bits `8`, value `0x12`, bits `32`, value `0x12345678` |
| `TestDecodeMidea, Decode64BitMessages` | bits `64`, value `0xFFFFFFFFFFFFFFFF` |
| `TestDecodeMidea, DecodeRealExample` | value `0xA18263FFFF6E` |
| `TestDecodeMidea, Issue1318_self_decode` | value `0xA4A3477F1979`, address `0`, command `0` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `MideaProtocol` | `SensorTemp` (7), `disableSensor` (1), `OffTimer` (6), `BeepDisable` (1), `Temp` (5), `useFahrenheit` (1), `Mode` (3), `Fan` (2), `Sleep` (1), `Power` (1), `Type` (3), `Header` (5) |

| Native state constant | Value |
| --- | --- |
| `kMideaACMinTempF` | 62 |
| `kMideaACMaxTempF` | 86 |
| `kMideaACMinTempC` | 17 |
| `kMideaACMaxTempC` | 30 |
| `kMideaACMinSensorTempC` | 0 |
| `kMideaACMaxSensorTempC` | 37 |
| `kMideaACMinSensorTempF` | 32 |
| `kMideaACMaxSensorTempF` | 99 |
| `kMideaACSensorTempOnTimerOff` | 127 |
| `kMideaACTimerOff` | 63 |
| `kMideaACCool` | 0 |
| `kMideaACDry` | 1 |
| `kMideaACAuto` | 2 |
| `kMideaACHeat` | 3 |
| `kMideaACFan` | 4 |
| `kMideaACFanAuto` | 0 |
| `kMideaACFanLow` | 1 |
| `kMideaACFanMed` | 2 |
| `kMideaACFanHigh` | 3 |
| `kMideaACToggleSwingV` | 178133768601470 |
| `kMideaACSwingVStep` | 178129473634172 |
| `kMideaACToggleSwingV` | 178129473634172 |
| `kMideaACToggleEcono` | 178133768601470 |
| `kMideaACToggleLight` | 178159538405237 |
| `kMideaACToggleTurbo` | 178163833372532 |
| `kMideaACToggle8CHeat` | 178189603176307 |
| `kMideaACQuietOn` | 178202488078190 |
| `kMideaACQuietOff` | 178206783045487 |
| `kMideaACTypeCommand` | 1 |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendMidea`.

State integrity is implemented by these helpers:

- `IRMideaAC::calcChecksum` uses `reverseBits` with result `reverseBits(sum, 8)`
- `IRMideaAC::validChecksum` uses `calcChecksum` with result `GETBITS64(state, 0, 8) == calcChecksum(state)`
- `IRMideaAC::checksum` uses `calcChecksum` writes `_.Sum = calcChecksum(_.remote_state)`

For test vectors and waveform expectations, see the test cases cited below.

## References

- [ir_Midea.cpp](../references/IRremoteESP8266/src/ir_Midea.cpp) (sendMidea, decodeMidea)
- [ir_Midea.h](../references/IRremoteESP8266/src/ir_Midea.h) (state fields, constants, and supported models)
- [ir_Midea_test.cpp](../references/IRremoteESP8266/test/ir_Midea_test.cpp) (TestDecodeMidea, NormalDecodeWithStrict, TestDecodeMidea, NormalDecodeWithRepeatAndStrict, TestDecodeMidea, DecodeWithNonStrictSizes, TestDecodeMidea, Decode64BitMessages, TestDecodeMidea, DecodeRealExample, TestDecodeMidea, Issue1318_self_decode)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
