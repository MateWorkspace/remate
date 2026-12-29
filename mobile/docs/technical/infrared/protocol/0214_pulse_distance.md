# Pulse-distance encoding

## Overview

**Statefulness:** Stateless. This format represents a waveform or pulse pattern. The carried signal can belong to a stateful or stateless protocol.

Pulse distance is an encoding shared by protocols such as NEC and Kaseikyo. `PULSE_DISTANCE` is also Arduino-IRremote’s generic fallback label for captures with distinct short and long spaces, including some captures whose marks vary.

## Signal and Timing

A short space represents `0` and a long space represents `1`. Marks are often equal in length. The binary model can also accommodate marks that vary with the bit value. Carrier, leader, duty and gap are determined by the concrete signal. The generic decoder clusters captured mark and space durations. Its minimum raw capture length is 18 entries, including the capture’s leading gap and the presumed header. The histogram defaults to 50 or 200 bins depending on memory, covering data durations below approximately 2.5 ms or 10 ms with 50 µs ticks.

## Frame Layout

The generic decoder assumes a header mark and space, binary symbols, and a stop mark. It returns a bit count, captured timings and raw data in machine-word chunks. Bit order defaults to LSB first and can be changed at build time. Concrete protocols supply any address, command or integrity fields.

## Commands and Buttons

Not applicable. Button meanings depend on the concrete protocol.

## Device State

Not applicable. The encoding does not define device state.

## Encoding and Transmission

Preserve a capture’s carrier, header, bit count and order, and the mark/space pair for each symbol. Emit one pair per bit. For its normal pulse-distance stop mark, the library uses the `1` mark duration. Pass the repeat period and count from the source signal. The generic decoder uses a default 100 ms idle-gap threshold and checks equality of the final raw word for repeat recognition. Its unit-test example sends seven bits `0x76` LSB first at 38 kHz, with a 5,950/500 µs header, a 550/1,450 µs `1` and a 1,550/500 µs `0`.

## References

- [Arduino-IRremote](../references/Arduino-IRremote/src/ir_DistanceWidthProtocol.hpp), `decodeDistanceWidth` and its unit-test captures.
- [Arduino-IRremote](../references/Arduino-IRremote/src/IRSend.hpp), `sendPulseDistanceWidthData`, `sendPulseDistanceWidth` and `sendPulseDistanceWidthFromArray`.
- [Arduino-IRremote](../references/Arduino-IRremote/README.md#2-encoding-schemes), binary IR encoding schemes.
- [Arduino-IRremote](../references/Arduino-IRremote/src/IRremote.hpp), IR_SEND_DUTY_CYCLE_PERCENT (30% library default).
