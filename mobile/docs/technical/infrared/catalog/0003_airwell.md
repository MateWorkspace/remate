# Airwell

## Overview

The source lists mappings for air conditioner.

## Protocol Mappings

| Device Family | Device Models | Remote Models | Protocol | Evidence |
| --- | --- | --- | --- | --- |
| Air conditioner | `DLS 21 DCI R410 AW` | `RC04`, `RC08W` | [AIRWELL](../protocol/0079_airwell.md) | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Airwell / Airwell row, line 9. |
| Air conditioner | Unknown | `RC08B` | [COOLIX](../protocol/0015_coolix.md) | [IRremoteESP8266 ir_Coolix.h](../references/IRremoteESP8266/src/ir_Coolix.h), Supports comments, line 20. |

## References

- [IRremoteESP8266 ir_Coolix.h](../references/IRremoteESP8266/src/ir_Coolix.h) — Supports comments.
- [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md) — Airwell / Airwell row.
