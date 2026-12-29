# Kelvinator

## Overview

**Statefulness:** Stateful.

The bundled IRremoteESP8266 library identifies this format as `KELVINATOR`. The relevant implementation entry points are `IRsend::sendKelvinator`, `IRrecv::decodeKelvinator`.

The source identifies Kelvinator YALIF Remote, Kelvinator KSV26CRC A/C, Kelvinator KSV26HRC A/C, Kelvinator KSV35CRC A/C, Kelvinator KSV35HRC A/C, Kelvinator KSV53HRC A/C, Kelvinator KSV62HRC A/C, Kelvinator KSV70CRC A/C, Kelvinator KSV70HRC A/C, Kelvinator KSV80HRC A/C, Gree YAPOF3 remote, Gree YAP0F8 remote, Sharp YB1FA remote, Sharp A5VEY A/C.

## Signal and Timing

| Sender | Header mark | Header space | 1 mark | 1 space | 0 mark | 0 space | Footer mark | Gap | Carrier | Duty |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `sendKelvinator` | 9010 µs | 4505 µs | 680 µs | 1530 µs | 680 µs | 510 µs | 0 µs | 0 µs | 38000 Hz | 50% |
| `sendKelvinator` | 0 µs | 0 µs | 680 µs | 1530 µs | 680 µs | 510 µs | 680 µs | 19975 µs | 38000 Hz | 50% |
| `sendKelvinator` | 0 µs | 0 µs | 680 µs | 1530 µs | 680 µs | 510 µs | 680 µs | 39950 µs | 38000 Hz | 50% |

Rows report the arguments for each distinct generic burst group in source order. A zero-length header or footer component is omitted by the sender.

## Frame Layout

The library dispatcher reports a default message width of 128 bits.

- `sendKelvinator` sends 4 payload bytes from `data`, LSB first within each byte, in buffer order.
- `sendKelvinator` sends 3 payload bits from `kKelvinatorCmdFooter`, LSB first.
- `sendKelvinator` sends 4 payload bytes from `data + 4`, LSB first within each byte, in buffer order.
- `sendKelvinator` sends 4 payload bytes from `data + 8`, LSB first within each byte, in buffer order.
- `sendKelvinator` sends 4 payload bytes from `data + 12`, LSB first within each byte, in buffer order.

In `KelvinatorProtocol` byte 0, the source lists these low-to-high bit fields: `Mode` 0–2, `Power` 3, `BasicFan` 4–5, `SwingAuto` 6.

In `KelvinatorProtocol` byte 1, the source lists these low-to-high bit fields: `Temp` 0–3.

In `KelvinatorProtocol` byte 2, the source lists these low-to-high bit fields: `Turbo` 4, `Light` 5, `IonFilter` 6, `XFan` 7.

In `KelvinatorProtocol` byte 4, the source lists these low-to-high bit fields: `SwingV` 0–3, `SwingH` 4.

In `KelvinatorProtocol` byte 7, the source lists these low-to-high bit fields: `Sum1` 4–7.

In `KelvinatorProtocol` byte 12, the source lists these low-to-high bit fields: `Quiet` 7.

In `KelvinatorProtocol` byte 14, the source lists these low-to-high bit fields: `Fan` 4–6.

In `KelvinatorProtocol` byte 15, the source lists these low-to-high bit fields: `Sum2` 4–7.

## Commands and Buttons

| State class | Implemented controls |
| --- | --- |
| `IRKelvinatorAC` | `setRaw`, `on`, `off`, `setPower`, `setTemp`, `setFan`, `setMode`, `setSwingVertical`, `setSwingHorizontal`, `setQuiet`, `setIonFilter`, `setLight`, `setXFan`, `setTurbo` |

## Device State

| Source type | Named fields (bit widths) |
| --- | --- |
| `KelvinatorProtocol` | `Mode` (3), `Power` (1), `BasicFan` (2), `SwingAuto` (1), `Temp` (4), `Turbo` (1), `Light` (1), `IonFilter` (1), `XFan` (1), `SwingV` (4), `SwingH` (1), `Sum1` (4), `Quiet` (1), `Fan` (3), `Sum2` (4) |

## Encoding and Transmission

Populate the transmitted word or state buffer and follow the corresponding sender: `IRsend::sendKelvinator`.

- `sendKelvinator` passes 0 extra repeat(s) to the generic sender for this burst group.

State integrity is implemented by these helpers:

- `IRKelvinatorAC::calcBlockChecksum` with result `sum & 0b1111`
- `IRKelvinatorAC::checksum` uses `calcBlockChecksum` writes `_.Sum1 = calcBlockChecksum(_.raw)`, `_.Sum2 = calcBlockChecksum(_.raw + 8)`
- `IRKelvinatorAC::validChecksum` uses `calcBlockChecksum`

## References

- [ir_Kelvinator.cpp](../references/IRremoteESP8266/src/ir_Kelvinator.cpp) (sendKelvinator, decodeKelvinator)
- [ir_Kelvinator.h](../references/IRremoteESP8266/src/ir_Kelvinator.h) (state fields, constants, and supported models)
- [ir_Kelvinator_test.cpp](../references/IRremoteESP8266/test/ir_Kelvinator_test.cpp) (waveform and state test cases)
- [IRremoteESP8266.h](../references/IRremoteESP8266/src/IRremoteESP8266.h) (decode_type_t and message sizes)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (defaultBits, minRepeats, send dispatch and pulse helpers)
