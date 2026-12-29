# Toshiba

## Overview

The source lists mappings for air conditioner, Akita EVO II air conditioner, and LCD television.

## Protocol Mappings

| Device Family | Device Models | Remote Models | Protocol | Evidence |
| --- | --- | --- | --- | --- |
| Air conditioner | `RAS-M10YKV-E`, `RAS-M13YKV-E`, `RAS-4M27YAV-E` | `WH-E1YE` | [COOLIX](../protocol/0015_coolix.md) | [IRremoteESP8266 ir_Coolix.h](../references/IRremoteESP8266/src/ir_Coolix.h), Supports comments, lines 23–26. |
| Air conditioner | `RAS 18SKP-ES`, `RAS-2558V`, `RAS-25SKVP2-ND`, `RAS-B13N3KV2`, `RAS-B13N3KVP-E` | `WC-L03SE`, `WH-TA01JE`, `WH-TA04NE`, `WH-UB03NJ` | [TOSHIBA_AC](../protocol/0032_toshiba_ac.md) | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Toshiba / Toshiba row, line 129. |
| Air conditioner | Unknown | Unknown | [TOSHIBA_AC](../protocol/0032_toshiba_ac.md) | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Toshiba / Toshiba row, line 129. Device description in source is Akita EVO II air conditioner. |
| Television | `42TL838` | Unknown | [NEC](../protocol/0003_nec.md) | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Toshiba / NEC row, line 98. Device description in source is LCD television. |

## References

- [IRremoteESP8266 ir_Coolix.h](../references/IRremoteESP8266/src/ir_Coolix.h) — Supports comments.
- [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md) — Toshiba / NEC row, Toshiba / Toshiba row.
