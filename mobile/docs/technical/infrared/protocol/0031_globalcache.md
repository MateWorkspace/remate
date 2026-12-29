# Global Cache

## Overview

**Statefulness:** Stateless. This format represents a waveform or pulse pattern. The carried signal can belong to a stateful or stateless protocol.

The bundled sender accepts the shortened Global Cache Control Tower IR format.

## Signal and Timing

The first word specifies frequency in hertz. Timings are counts of carrier periods, converted to microseconds with a minimum duration of 80 µs. The sender uses its default 50% duty cycle.

## Frame Layout

Three unsigned words contain frequency, emission count, and a one-based repeat start position within the duration data. The remaining words alternate mark and space, starting with a mark.

## Commands and Buttons

Unknown. Button meanings belong to individual Control Tower records.

## Device State

Not applicable.

## Encoding and Transmission

Remove the command prefix, emitter ID, and request ID from a Global Cache sendir record. Start the first emission at the first duration and later emissions at the supplied repeat offset. The implementation caps the total count at 50 and preserves mark/space parity relative to the original buffer. The source example begins `38000,1,1,9,70,9,30,9`.

## References

- [ir_GlobalCache.cpp](../references/IRremoteESP8266/src/ir_GlobalCache.cpp) (sendGC and shortened record example)
- [IRsend.h](../references/IRremoteESP8266/src/IRsend.h) (default duty)
