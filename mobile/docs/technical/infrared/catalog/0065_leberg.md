# Leberg

## Overview

The source lists mappings for air conditioner.

## Protocol Mappings

| Device Family | Device Models | Remote Models | Protocol | Evidence |
| --- | --- | --- | --- | --- |
| Air conditioner | `LBS-TOR07` | Unknown | [TCL112AC](../protocol/0057_tcl112ac.md) | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Leberg / Tcl row, line 122. Library profile TAC09CHSD. [IRremoteESP8266 ir_Tcl.cpp](../references/IRremoteESP8266/src/ir_Tcl.cpp), IRTcl112Ac::getModel and IRTcl112Ac::setModel, lines 154–163. |

## References

- [IRremoteESP8266 ir_Tcl.cpp](../references/IRremoteESP8266/src/ir_Tcl.cpp) — IRTcl112Ac::getModel and IRTcl112Ac::setModel.
- [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md) — Leberg / Tcl row.
