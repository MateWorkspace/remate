# Electrolux

## Overview

The source lists mappings for air conditioner, EACM CL/N3 series air conditioner, and Hob2Hood cooktop and extractor hood.

## Protocol Mappings

| Device Family | Device Models | Remote Models | Protocol | Evidence |
| --- | --- | --- | --- | --- |
| Air conditioner | `YKR-H/531E` | Unknown | [ELECTRA_AC](../protocol/0048_electra_ac.md) | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Electrolux / Electra row, line 34. |
| Air conditioner | Unknown | Unknown | Unknown variant. Family formats include [TCL112AC](../protocol/0057_tcl112ac.md), [TCL96AC](../protocol/0119_tcl96ac.md). | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Electrolux / Tcl row, line 121. The source names the appliance series and describes a remote without an identifier. Device description in source is EACM CL/N3 series air conditioner. |
| Hob2Hood cooktop and extractor hood | Unknown | Unknown | [HOB2HOOD](../protocol/0220_hob2hood.md) | [Arduino-IRremote ReceiveAndSendHob2Hood.ino](../references/Arduino-IRremote/examples/ReceiveAndSendHob2Hood/ReceiveAndSendHob2Hood.ino), example description and captured commands, line 4. The cooktop sends commands to the hood. |

## References

- [Arduino-IRremote ReceiveAndSendHob2Hood.ino](../references/Arduino-IRremote/examples/ReceiveAndSendHob2Hood/ReceiveAndSendHob2Hood.ino) — example description and captured commands.
- [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md) — Electrolux / Electra row, Electrolux / Tcl row.
