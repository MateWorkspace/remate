# Daikin

## Overview

The source covers Daikin air conditioners and remote controls across multiple frame formats. Match the exact device or remote identifier where the variant is documented.

## Protocol Mappings

| Device Family | Device Models | Remote Models | Protocol | Evidence |
| --- | --- | --- | --- | --- |
| Air conditioner | `FTXB09AXVJU`, `FTXB12AXVJU`, `FTXB24AXVJU` | Unknown | [DAIKIN128](../protocol/0068_daikin128.md) | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Daikin / Daikin row, line 24. Device description in source is 17 Series air conditioner. |
| Air conditioner | `FTE12HV2S` | Unknown | Unknown variant. Family formats include [DAIKIN](../protocol/0016_daikin.md), [DAIKIN2](../protocol/0053_daikin2.md), [DAIKIN64](../protocol/0078_daikin64.md), [DAIKIN128](../protocol/0068_daikin128.md), [DAIKIN152](../protocol/0070_daikin152.md), [DAIKIN160](../protocol/0065_daikin160.md), [DAIKIN176](../protocol/0067_daikin176.md), [DAIKIN200](../protocol/0114_daikin200.md), [DAIKIN216](../protocol/0061_daikin216.md), [DAIKIN312](../protocol/0122_daikin312.md). | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Daikin / Daikin row, line 24. |
| Air conditioner | Unknown | `ARC443A5`, `ARC466A12`, `ARC466A33` | [DAIKIN](../protocol/0016_daikin.md) | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Daikin / Daikin row, line 24. |
| Air conditioner | Unknown | `ARC433**` | [DAIKIN](../protocol/0016_daikin.md) | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Daikin / Daikin row, line 24. The source gives a wildcard and separately lists ARC433B69 under DAIKIN216. |
| Air conditioner | Unknown | `BRC52B63` | [DAIKIN128](../protocol/0068_daikin128.md) | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Daikin / Daikin row, line 24. |
| Air conditioner | Unknown | `ARC480A5` | [DAIKIN152](../protocol/0070_daikin152.md) | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Daikin / Daikin row, line 24. |
| Air conditioner | Unknown | `ARC423A5` | [DAIKIN160](../protocol/0065_daikin160.md) | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Daikin / Daikin row, line 24. |
| Air conditioner | `FFQ35B8V1B` | `BRC4C151`, `BRC4C153` | [DAIKIN176](../protocol/0067_daikin176.md) | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Daikin / Daikin row, line 24. |
| Air conditioner | `FTXZ25NV1B`, `FTXZ35NV1B`, `FTXZ50NV1B` | `ARC477A1` | [DAIKIN2](../protocol/0053_daikin2.md) | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Daikin / Daikin row, line 24. |
| Air conditioner | Unknown | `BRC4M150W16` | [DAIKIN200](../protocol/0114_daikin200.md) | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Daikin / Daikin row, line 24. |
| Air conditioner | `FTQ60TV16U2` | `ARC433B69`, `ARC484A4` | [DAIKIN216](../protocol/0061_daikin216.md) | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Daikin / Daikin row, line 24. |
| Air conditioner | `FTXM20R5V1B` | `ARC466A67` | [DAIKIN312](../protocol/0122_daikin312.md) | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Daikin / Daikin row, line 24. |
| Air conditioner | Unknown | `ARC466A58` | [DAIKIN312](../protocol/0122_daikin312.md) | [IRremoteESP8266 ir_Daikin.h](../references/IRremoteESP8266/src/ir_Daikin.h), Supports comments, line 57. |
| Air conditioner | `FTWX35AXV1` | `DGS01` | [DAIKIN64](../protocol/0078_daikin64.md) | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Daikin / Daikin row, line 24. |
| Air conditioner | Unknown | Unknown | [DAIKIN64](../protocol/0078_daikin64.md) | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Daikin / Daikin row, line 24. Device description in source is FFN-C/FCN-F Series air conditioner. |
| Air conditioner | Unknown | Unknown | [DAIKIN](../protocol/0016_daikin.md) | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Daikin / Daikin row, line 24. Device description in source is FTXM-M air conditioner. |
| Air conditioner | Unknown | Unknown | [DAIKIN](../protocol/0016_daikin.md) | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Daikin / Daikin row, line 24. Device description in source is M Series air conditioner. |

## References

- [IRremoteESP8266 ir_Daikin.h](../references/IRremoteESP8266/src/ir_Daikin.h) — Supports comments.
- [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md) — Daikin / Daikin row.
