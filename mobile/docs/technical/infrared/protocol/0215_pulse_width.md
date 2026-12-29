# Pulse-width encoding

## Overview

**Statefulness:** Stateless. This format represents a waveform or pulse pattern. The carried signal can belong to a stateful or stateless protocol.

Pulse width is an encoding shared by concrete protocols such as Sony SIRC. `PULSE_WIDTH` is also the generic Arduino-IRremote label for captures with distinct short and long marks and one data-space duration.

## Signal and Timing

A short mark represents `0` and a long mark represents `1`. Both use the same following space, with the last symbol’s idle merging into the interframe gap. Carrier, header, duty and gap come from the concrete signal. The generic decoder clusters captured mark and space durations. Its minimum raw capture length is 18 entries, including the capture’s leading gap and the presumed header. The histogram defaults to 50 or 200 bins depending on memory, covering data durations below approximately 2.5 ms or 10 ms with 50 µs ticks.

## Frame Layout

The generic decoder assumes a header mark and space and counts one data bit per remaining mark/space pair using the final mark as data. Its raw words default to LSB first, with a build option for MSB first. Address, command and integrity fields depend on the concrete protocol.

## Commands and Buttons

Not applicable. Button meanings depend on the concrete protocol.

## Device State

Not applicable. The encoding does not define device state.

## Encoding and Transmission

Preserve the capture’s carrier, header, bit count and order. Emit each bit as its short or long mark followed by the fixed space. Pass the repeat period and count from the source signal. The unit-test example sends `0x87654321` as 32 LSB-first bits at 38 kHz with a 950/550 µs header, a 600 µs `1` mark, a 300 µs `0` mark and a 300 µs data space. This equal-space configuration ends with the final data mark and requires no additional stop mark.

## References

- [Arduino-IRremote](../references/Arduino-IRremote/src/ir_DistanceWidthProtocol.hpp), `decodeDistanceWidth` and its unit-test captures.
- [Arduino-IRremote](../references/Arduino-IRremote/src/IRSend.hpp), `sendPulseDistanceWidthData`, `sendPulseDistanceWidth` and `sendPulseDistanceWidthFromArray`.
- [Arduino-IRremote](../references/Arduino-IRremote/README.md#2-encoding-schemes), binary IR encoding schemes.
- [Arduino-IRremote](../references/Arduino-IRremote/src/IRremote.hpp), IR_SEND_DUTY_CYCLE_PERCENT (30% library default).
