# Bang & Olufsen

## Overview

**Statefulness:** Stateless.

Bang & Olufsen uses a 455 kHz IR carrier and a pulse-distance format that encodes changes relative to the previous bit. Arduino-IRremote also source-defines a Datalink timing mode with different marks and a longer header allowance.

## Signal and Timing

455 kHz IR carrier. Arduino-IRremote’s configurable PWM duty defaults to 30%, while exact duty depends on the sender backend. Each IR mark is 200 µs. Spaces after that mark are 2,925 µs for transition to `0`, 6,050 µs for the previous value again, and 9,175 µs for transition to `1`. The four initial spaces are 2,925, 2,925, 15,425 and 2,925 µs in order. The trailing symbol has a 12,300 µs space and is followed by a final 200 µs mark. The back-to-back sender uses that final mark in place of the next frame’s first mark, adding no intervening idle gap. Datalink substitutes a 1,562 µs mark and subtracts it from the same nominal symbol periods.

## Frame Layout

The ordinary 16-bit payload contains an 8-bit header/address and an 8-bit command, both sent most significant bit (MSB) first. Four initial symbols include a fixed zero that initializes the previous-bit state. A trailing symbol and final mark close the payload. Longer raw header formats exist in the implementation, with an optional Datalink decoder supporting up to 32 header bits and eight data bits. An integrity field is unknown.

## Commands and Buttons

Unknown. The implementation exposes command data without a button map.

## Device State

Not applicable. The frame carries a command and contains no device-state snapshot.

## Encoding and Transmission

After the start sequence, initialize the previous value to `0`. Compare the next bit with that value and emit the corresponding equal or transition symbol. Update the previous value and continue through the command. Emit the trailing symbol and final mark. The source includes a 16-bit capture of about 134.4 ms. For non-default header widths, verify the raw payload directly: the convenience wrappers shift the header by the requested header width, which is only the same as the command width on the default 8-bit path.

## References

- [Arduino-IRremote](../references/Arduino-IRremote/src/ir_BangOlufsen.hpp), source capture, `BEO_*` constants, `sendBangOlufsenRaw`, `sendBangOlufsenRawDataLink` and decoder options.
- [Arduino-IRremote](../references/Arduino-IRremote/src/IRProtocol.h), `BEO_KHZ`.
- [Arduino-IRremote](../references/Arduino-IRremote/src/IRremote.hpp), IR_SEND_DUTY_CYCLE_PERCENT (30% library default).
