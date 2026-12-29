# Teknopoint

## Overview

IRremoteESP8266 lists two protocols for the Allegro SSA-09H and GZ-055B-E1. Verify the frame format of the specific capture before selecting a protocol.

## Protocol Mappings

| Device Family | Device Models | Remote Models | Protocol | Evidence |
| --- | --- | --- | --- | --- |
| Air conditioner | `Allegro SSA-09H` | `GZ-055B-E1` | [TCL112AC](../protocol/0057_tcl112ac.md) | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Teknopoint / Tcl row, line 124. Library profile GZ055BE1. [IRremoteESP8266 ir_Tcl.cpp](../references/IRremoteESP8266/src/ir_Tcl.cpp), IRTcl112Ac::getModel and IRTcl112Ac::setModel, lines 154–163. |
| Air conditioner | `Allegro SSA-09H` | `GZ-055B-E1`, `GZ01-BEJ0-000` | [TEKNOPOINT](../protocol/0102_teknopoint.md) | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Teknopoint / Teknopoint row, line 127. |

## References

- [IRremoteESP8266 ir_Tcl.cpp](../references/IRremoteESP8266/src/ir_Tcl.cpp) — IRTcl112Ac::getModel and IRTcl112Ac::setModel.
- [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md) — Teknopoint / Tcl row, Teknopoint / Teknopoint row.
