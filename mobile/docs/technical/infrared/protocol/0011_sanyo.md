# Sanyo

## Overview

**Statefulness:** Stateless. Provisional for the legacy button and repeat decoder. The bundled implementation is disabled and the wire format is unverified.

The bundled legacy Sanyo decoder is commented out as unreliable. The supported Sanyo LC7461 and A/C variants have separate protocol documentation.

## Signal and Timing

The disabled decoder references Sanyo mark and space constants. Carrier, duty cycle, and on-device timing for this legacy format are unverified.

## Frame Layout

Unverified. The legacy decoder accepts a bit stream and has a separate repeat path. The live LC7461 decoder is a distinct implementation.

## Commands and Buttons

Unknown.

## Device State

Unknown.

## Encoding and Transmission

No legacy `SANYO` sender is dispatched by this library. For the live television decoder, see [Sanyo LC7461](0022_sanyo_lc7461.md).

## References

- [ir_Sanyo.cpp](../references/IRremoteESP8266/src/ir_Sanyo.cpp) (disabled decodeSanyo routine)
- [IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) (send dispatch and defaultBits)
