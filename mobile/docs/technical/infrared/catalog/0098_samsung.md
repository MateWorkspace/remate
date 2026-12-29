# Samsung

## Overview

The source lists mappings for air conditioner, blu-ray player, soundbar, and television, and documents the Samsung48 format without a device family mapping.

## Protocol Mappings

| Device Family | Device Models | Remote Models | Protocol | Evidence |
| --- | --- | --- | --- | --- |
| Air conditioner | `AR09FSSDAWKNFA`, `AR09HSFSBWKN`, `AR12HSSDBWKNEU`, `AR12KSFPEWQNET`, `AR12NXCXAWKXEU`, `AR12TXEAAWKNEU` | `DB93-14195A`, `DB96-24901C` | [SAMSUNG_AC](../protocol/0046_samsung_ac.md) | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Samsung / Samsung row, line 109. |
| Blu-ray player | Unknown | `AK59-00167A` | [SAMSUNG36](../protocol/0056_samsung36.md) | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Samsung / Samsung row, line 109. |
| Soundbar | `HW-J551` | `AH59-02692E` | [SAMSUNG36](../protocol/0056_samsung36.md) | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Samsung / Samsung row, line 109. |
| Television | Unknown | `BN59-01180A` | [SAMSUNG](../protocol/0007_samsung.md) | [Arduino-IRremote ReceiveOneAndSendMultiple.ino](../references/Arduino-IRremote/examples/ReceiveOneAndSendMultiple/ReceiveOneAndSendMultiple.ino), remote model comment and IRSendWithDelay, line 47. |
| Television | `UA55H6300`, `UE40K5510AUXRU` | `BN59-01178B` | [SAMSUNG](../protocol/0007_samsung.md) | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Samsung / Samsung row, line 109. |
| Unknown | Unknown | `DB63-03556X003` | Unknown variant. Family formats include [SAMSUNG](../protocol/0007_samsung.md), [SAMSUNG36](../protocol/0056_samsung36.md), [SAMSUNG_AC](../protocol/0046_samsung_ac.md). | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Samsung / Samsung row, line 109. |
| Unknown | Unknown | `DB93-16761C` | Unknown variant. Family formats include [SAMSUNG](../protocol/0007_samsung.md), [SAMSUNG36](../protocol/0056_samsung36.md), [SAMSUNG_AC](../protocol/0046_samsung_ac.md). | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Samsung / Samsung row, line 109. |
| Unknown | Unknown | `IEC-R03` | Unknown variant. Family formats include [SAMSUNG](../protocol/0007_samsung.md), [SAMSUNG36](../protocol/0056_samsung36.md), [SAMSUNG_AC](../protocol/0046_samsung_ac.md). | [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md), Samsung / Samsung row, line 109. |
| Unknown | Unknown | Unknown | [SAMSUNG48](../protocol/0217_samsung48.md) | [Arduino-IRremote ir_Samsung.hpp](../references/Arduino-IRremote/src/ir_Samsung.hpp), `SamsungProtocolConstants` and `sendSamsung48`. No device family is documented. |

## References

- [Arduino-IRremote ReceiveOneAndSendMultiple.ino](../references/Arduino-IRremote/examples/ReceiveOneAndSendMultiple/ReceiveOneAndSendMultiple.ino) — remote model comment and IRSendWithDelay.
- [Arduino-IRremote ir_Samsung.hpp](../references/Arduino-IRremote/src/ir_Samsung.hpp) — `SamsungProtocolConstants` and `sendSamsung48`.
- [IRremoteESP8266 Supported Protocols](../references/IRremoteESP8266/SupportedProtocols.md) — Samsung / Samsung row.
