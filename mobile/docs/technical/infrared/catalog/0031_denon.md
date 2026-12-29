# Denon

## Overview

The source lists mappings for A/V receiver.

## Protocol Mappings

| Device Family | Device Models | Remote Models | Protocol | Evidence |
| --- | --- | --- | --- | --- |
| A/V receiver | `AVR-3801` | Unknown | Unverified [DENON](../protocol/0017_denon.md) | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Denon / Denon row, line 26. The source marks this association as probable. |
| Unknown | Unknown | Unknown | [KASEIKYO_DENON](../protocol/0206_kaseikyo_denon.md) | [Arduino-IRremote ir_Kaseikyo.hpp](../references/Arduino-IRremote/src/ir_Kaseikyo.hpp), Denon vendor ID, line 114. |

## References

- [Arduino-IRremote ir_Kaseikyo.hpp](../references/Arduino-IRremote/src/ir_Kaseikyo.hpp) — Denon vendor ID.
- [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md) — Denon / Denon row.
