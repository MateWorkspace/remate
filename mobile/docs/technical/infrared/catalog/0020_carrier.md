# Carrier

## Overview

The source maps Carrier air conditioners to Carrier and Toshiba formats. It also lists models under a joint [Carrier/Surrey label](0108_surrey.md).

## Protocol Mappings

| Device Family | Device Models | Remote Models | Protocol | Evidence |
| --- | --- | --- | --- | --- |
| Air conditioner | Unknown | `40GKX0E2006` | [CARRIER_AC128](../protocol/0116_carrier_ac128.md) | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Carrier / Carrier row, line 18. |
| Air conditioner | `342WM100CT` | `3021203 RR03-S` | [CARRIER_AC84](../protocol/0125_carrier_ac84.md) | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Carrier / Carrier row, line 18. |
| Air conditioner | `42NQV025M2 / 38NYV025M2`, `42NQV035M2 / 38NYV035M2`, `42NQV050M2 / 38NYV050M2`, `42NQV060M2 / 38NYV060M2` | Unknown | [TOSHIBA_AC](../protocol/0032_toshiba_ac.md) | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Carrier / Toshiba row, line 128. |

## References

- [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md) — Carrier / Carrier row, Carrier / Toshiba row.
