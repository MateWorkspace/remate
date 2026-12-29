# Bose Wave

## Overview

**Statefulness:** Stateless.

The Arduino-IRremote implementation was contributed for Bose Wave Radio CD. Its encoding matches the 16-bit Bose family representation in IRremoteESP8266, tested there on the Bose TV Speaker with slightly different nominal timings.

## Signal and Timing

38 kHz carrier and 30% Arduino-IRremote default duty. Header mark/space are 1,014/1,468 µs. Data marks are 520 µs, with 468 µs space for `0` or 1,468 µs space for `1`. The stop mark is 520 µs. The sender targets 75 ms between frame starts. The source records an approximately 51.2 ms idle space between held-button frames on a reference remote.

## Frame Layout

16 bits, LSB first. The first byte is an 8-bit command and the second its bitwise complement. The receiver requires `command ^ complement == 0xFF`.

## Commands and Buttons

Unknown. The implementation exposes command data without a button map.

## Device State

Not applicable. The frame carries a command and contains no device-state snapshot.

## Encoding and Transmission

Place the command in the low byte and `~command & 0xFF` in the high byte. Send the header, 16 pulse-distance symbols and the stop mark. Each repeat is a complete copy. The decoder uses a 62 ms idle gap threshold when classifying repeats.

## References

- [Arduino-IRremote](../references/Arduino-IRremote/src/ir_BoseWave.hpp), `BoseWaveProtocolConstants`, `sendBoseWave` and `decodeBoseWave`.
- [IRremoteESP8266](../references/IRremoteESP8266/src/ir_Bose.cpp), `sendBose`, `decodeBose` and tested equipment.
- [Arduino-IRremote](../references/Arduino-IRremote/src/IRremote.hpp), IR_SEND_DUTY_CYCLE_PERCENT (30% library default).
