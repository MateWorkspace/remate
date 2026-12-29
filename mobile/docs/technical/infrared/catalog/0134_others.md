# Others

## Overview

The sources document generic and unbranded infrared protocols without a documented device brand or device family mapping.

## Protocol Mappings

| Device Family | Device Models | Remote Models | Protocol | Evidence |
| --- | --- | --- | --- | --- |
| Unknown | Unknown | Unknown | [COOLIX48](../protocol/0110_coolix48.md) | [IRremoteESP8266 ir_Coolix.cpp](../references/IRremoteESP8266/src/ir_Coolix.cpp), `sendCoolix48` and `decodeCoolix48`. No brand or device family is documented. |
| Unknown | Unknown | Unknown | [FAST](../protocol/0204_fast.md) | [Arduino-IRremote ir_FAST.hpp](../references/Arduino-IRremote/src/ir_FAST.hpp), `sendFAST` and `decodeFAST`. No brand or device family is documented. |
| Unknown | Unknown | Unknown | [KASEIKYO](../protocol/0205_kaseikyo.md) | [Arduino-IRremote ir_Kaseikyo.hpp](../references/Arduino-IRremote/src/ir_Kaseikyo.hpp), `KaseikyoProtocolConstants`, `sendKaseikyo` and `decodeKaseikyo`. Generic vendor-ID fallback; no specific brand or device family is documented. |
| Unknown | Unknown | Unknown | [NEC2](../protocol/0211_nec2.md) | [Arduino-IRremote ir_NEC.hpp](../references/Arduino-IRremote/src/ir_NEC.hpp), `NEC2ProtocolConstants`, `sendNEC2` and `decodeNEC`. No brand or device family is documented. |
| Unknown | Unknown | Unknown | [NEC_LIKE](../protocol/0026_nec_like.md) | [IRremoteESP8266 IRrecv.cpp](../references/IRremoteESP8266/src/IRrecv.cpp), `IRrecv::decode` relaxed NEC fallback. No brand or device family is documented. |
| Unknown | Unknown | Unknown | [OPENLASIR](../protocol/0213_openlasir.md) | [Arduino-IRremote ir_OpenLASIR.hpp](../references/Arduino-IRremote/src/ir_OpenLASIR.hpp), `sendOpenLASIR` and `decodeOpenLASIR`. No brand or device family is documented. |
| Unknown | Unknown | Unknown | [PULSE_DISTANCE](../protocol/0214_pulse_distance.md) | [Arduino-IRremote ir_DistanceWidthProtocol.hpp](../references/Arduino-IRremote/src/ir_DistanceWidthProtocol.hpp), `decodeDistanceWidth` generic fallback. Encoding only; no brand or device family is documented. |
| Unknown | Unknown | Unknown | [PULSE_WIDTH](../protocol/0215_pulse_width.md) | [Arduino-IRremote ir_DistanceWidthProtocol.hpp](../references/Arduino-IRremote/src/ir_DistanceWidthProtocol.hpp), `decodeDistanceWidth` generic fallback. Encoding only; no brand or device family is documented. |
| Unknown | Unknown | Unknown | [RAW](../protocol/0030_raw.md) | [IRremoteESP8266 IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp), `sendRaw`. Waveform transport only; no brand or device family is documented. |
| Unknown | Unknown | Unknown | [RC6A](../protocol/0216_rc6a.md) | [Arduino-IRremote ir_RC5_RC6.hpp](../references/Arduino-IRremote/src/ir_RC5_RC6.hpp), `RC6A_BITS`, `sendRC6A` and `decodeRC6`. No specific brand or device family is documented. |

## References

- [IRremoteESP8266 ir_Coolix.cpp](../references/IRremoteESP8266/src/ir_Coolix.cpp) — `sendCoolix48` and `decodeCoolix48`.
- [Arduino-IRremote ir_FAST.hpp](../references/Arduino-IRremote/src/ir_FAST.hpp) — `sendFAST` and `decodeFAST`.
- [Arduino-IRremote ir_Kaseikyo.hpp](../references/Arduino-IRremote/src/ir_Kaseikyo.hpp) — `KaseikyoProtocolConstants`, `sendKaseikyo` and `decodeKaseikyo`.
- [Arduino-IRremote ir_NEC.hpp](../references/Arduino-IRremote/src/ir_NEC.hpp) — `NEC2ProtocolConstants`, `sendNEC2` and `decodeNEC`.
- [IRremoteESP8266 IRrecv.cpp](../references/IRremoteESP8266/src/IRrecv.cpp) — `IRrecv::decode` relaxed NEC fallback.
- [Arduino-IRremote ir_OpenLASIR.hpp](../references/Arduino-IRremote/src/ir_OpenLASIR.hpp) — `sendOpenLASIR` and `decodeOpenLASIR`.
- [Arduino-IRremote ir_DistanceWidthProtocol.hpp](../references/Arduino-IRremote/src/ir_DistanceWidthProtocol.hpp) — `decodeDistanceWidth`.
- [IRremoteESP8266 IRsend.cpp](../references/IRremoteESP8266/src/IRsend.cpp) — `sendRaw`.
- [Arduino-IRremote ir_RC5_RC6.hpp](../references/Arduino-IRremote/src/ir_RC5_RC6.hpp) — `RC6A_BITS`, `sendRC6A` and `decodeRC6`.
