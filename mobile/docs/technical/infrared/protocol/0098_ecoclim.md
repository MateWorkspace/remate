# EcoClim

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `ECOCLIM`. The relevant implementation entry points are `IRsend::sendEcoclim`, `IRrecv::decodeEcoclim`.

The source identifies EcoClim HYSFR-P348 remote, EcoClim ZC200DPO A/C.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendEcoclim` | 5730 µs | 1935 µs | 440 µs | 1739 µs | 440 µs | 637 µs | 0 µs | 0 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

- `sendEcoclim` enables a carrier of 38000 Hz at 50% duty.
- `sendEcoclim` also emits protocol-specific pulses outside the generic burst calls: mark 7820 µs, space 100000 µs. Check the sender for loop and branch placement.

## Frame Layout

The library dispatcher reports a default message width of 56 bits.

- `sendEcoclim` sends `nbits` payload bits from `data`, MSB first.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IREcoclimAc` | `setRaw`, `setTemp`, `setSensorTemp`, `setPower`, `on`, `off`, `setFan`, `setMode`, `setClock`, `setType`, `setOnTimer`, `setOffTimer` |

The bundled tests verify these decoded values. Button labels are only available where the cited test identifies them.

| Test case | Decoded values |
| --- | --- |
| `TestDecodeEcoclim, SyntheticSelfDecode` | value `0x110673AEFFFF72`, value `0x93B` |
| `TestDecodeEcoclim, RealExample` | value `0x110673AEFFFF72`, value `0x93B`, value `0x15594507FFFF0A` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `EcoclimProtocol` | `DipConfig` (4), `OffTenMins` (3), `OffHours` (5), `OnTenMins` (3), `OnHours` (5), `Clock` (11), `Fan` (2), `Power` (1), `Clear` (1), `Temp` (5), `Mode` (3), `SensorTemp` (5) |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendEcoclim`.

- `sendEcoclim` passes 0 extra repeat(s) to the generic sender for this burst group.

Integrity field details are unverified unless identified in the frame layout or cited sender.

For test vectors and waveform expectations, see the test cases cited below.

## References

- [ir_Ecoclim.cpp](../references/IRremoteESP8266/src/ir_Ecoclim.cpp) (sendEcoclim, decodeEcoclim)
- [ir_Ecoclim.h](../references/IRremoteESP8266/src/ir_Ecoclim.h) (state fields, constants, and supported models)
- [ir_Ecoclim_test.cpp](../references/IRremoteESP8266/test/ir_Ecoclim_test.cpp) (TestDecodeEcoclim, SyntheticSelfDecode, TestDecodeEcoclim, RealExample)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
