# Sanyo

## Overview

The source covers Sanyo air conditioners, their remotes, two IR chips, and the Sanyo A/C 88 format without a device family mapping. Its historical SA 8650B decoder is disabled.

## Protocol Mappings

| Device Family | Device Models | Remote Models | Protocol | Evidence |
| --- | --- | --- | --- | --- |
| Air conditioner | `SAP-K121AHA`, `SAP-K242AH` | `RCS-2HS4E`, `RCS-2S4E` | [SANYO_AC](../protocol/0089_sanyo_ac.md) | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Sanyo / Sanyo row, line 110. |
| Air conditioner | `SAP-KMRV124EHE` | `RCS-4MHVPIS4EE` | [SANYO_AC152](../protocol/0121_sanyo_ac152.md) | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Sanyo / Sanyo row, line 110. |
| IR decoder IC | `SA 8650B` | Unknown | [SANYO](../protocol/0011_sanyo.md) | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Sanyo / Sanyo row, line 110. Historical library decoder is disabled. |
| IR transmitter IC | `LC7461` | Unknown | [SANYO_LC7461](../protocol/0022_sanyo_lc7461.md) | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Sanyo / Sanyo row, line 110. |
| Unknown | Unknown | Unknown | [SANYO_AC88](../protocol/0105_sanyo_ac88.md) | [IRremoteESP8266 ir_Sanyo.cpp](../references/IRremoteESP8266/src/ir_Sanyo.cpp), `sendSanyoAc88` and `decodeSanyoAc88`. No device family is documented. |

## References

- [IRremoteESP8266 ir_Sanyo.cpp](../references/IRremoteESP8266/src/ir_Sanyo.cpp) — `sendSanyoAc88` and `decodeSanyoAc88`.
- [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md) — Sanyo / Sanyo row.
