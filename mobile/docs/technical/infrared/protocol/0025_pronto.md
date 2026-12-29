# Pronto Hex

## Overview

**Statefulness:** Stateless. This format represents a waveform or pulse pattern. The carried signal can belong to a stateful or stateless protocol.

Pronto Hex is an interchange format for IR waveforms. This sender supports raw type `0000`.

The Arduino-IRremote sender also accepts `0100` for an unmodulated learned signal.

## Signal and Timing

Frequency in hertz is the truncated result of 1,000,000 divided by the frequency word times 0.241246. The sender turns duration counts into microseconds using the corresponding carrier period and the default 50% duty cycle.

## Frame Layout

Four 16-bit hex words contain the type, frequency divisor, intro burst-pair count, and repeat burst-pair count. Each remaining pair is a mark followed by a space. The intro sequence precedes the repeat sequence.

## Commands and Buttons

Unknown. The raw record carries waveform durations. The source shows a Sony 20-bit DVD command as a worked example.

## Device State

Not applicable.

## Encoding and Transmission

Parse the space-separated words as hexadecimal and validate sequence lengths using twice each pair count. Send the intro once, then send the repeat sequence the requested number of times. For a record with no intro, increment that count so the repeat sequence is sent at least once. An example source header is `0000 0067 0000 0015`.

Arduino-IRremote validates the exact total word count and multiplies each duration by a rounded integer microsecond timebase, saturating each value at 65,535 µs. Its sender omits the final trailing gap and only emits repeat bursts when requested. It also provides functions to print captured raw timings back as Pronto Hex.

## References

- [Arduino-IRremote ir_Pronto.hpp](../references/Arduino-IRremote/src/ir_Pronto.hpp) (learned tokens, timing conversion, raw sending, and capture formatting)

- [ir_Pronto.cpp](../references/IRremoteESP8266/src/ir_Pronto.cpp) (sendPronto and Sony DVD example)
- [IRsend.h](../references/IRremoteESP8266/src/IRsend.h) (default duty)
