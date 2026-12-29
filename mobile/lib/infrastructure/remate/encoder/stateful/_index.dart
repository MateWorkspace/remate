import '../utils/codec.dart';
import 'airton.dart' as airton;
import 'airwell.dart' as airwell;
import 'amcor.dart' as amcor;
import 'argo.dart' as argo;
import 'arris.dart' as arris;
import 'bluestarheavy.dart' as bluestarheavy;
import 'bosch144.dart' as bosch144;
import 'carrier_ac128.dart' as carrier_ac128;
import 'carrier_ac64.dart' as carrier_ac64;
import 'carrier_ac84.dart' as carrier_ac84;
import 'coolix.dart' as coolix;
import 'coolix48.dart' as coolix48;
import 'corona_ac.dart' as corona_ac;
import 'daikin.dart' as daikin;
import 'daikin128.dart' as daikin128;
import 'daikin152.dart' as daikin152;
import 'daikin160.dart' as daikin160;
import 'daikin176.dart' as daikin176;
import 'daikin2.dart' as daikin2;
import 'daikin200.dart' as daikin200;
import 'daikin216.dart' as daikin216;
import 'daikin312.dart' as daikin312;
import 'daikin64.dart' as daikin64;
import 'delonghi_ac.dart' as delonghi_ac;
import 'ecoclim.dart' as ecoclim;
import 'electra_ac.dart' as electra_ac;
import 'eurom.dart' as eurom;
import 'fujitsu_ac.dart' as fujitsu_ac;
import 'goodweather.dart' as goodweather;
import 'gree.dart' as gree;
import 'haier_ac.dart' as haier_ac;
import 'haier_ac160.dart' as haier_ac160;
import 'haier_ac176.dart' as haier_ac176;
import 'haier_ac_yrw02.dart' as haier_ac_yrw02;
import 'hitachi_ac.dart' as hitachi_ac;
import 'hitachi_ac1.dart' as hitachi_ac1;
import 'hitachi_ac2.dart' as hitachi_ac2;
import 'hitachi_ac264.dart' as hitachi_ac264;
import 'hitachi_ac296.dart' as hitachi_ac296;
import 'hitachi_ac3.dart' as hitachi_ac3;
import 'hitachi_ac344.dart' as hitachi_ac344;
import 'hitachi_ac424.dart' as hitachi_ac424;
import 'kelon.dart' as kelon;
import 'kelon168.dart' as kelon168;
import 'kelvinator.dart' as kelvinator;
import 'legopf.dart' as legopf;
import 'lg.dart' as lg;
import 'lg2.dart' as lg2;
import 'marantz.dart' as marantz;
import 'metz.dart' as metz;
import 'midea.dart' as midea;
import 'mirage.dart' as mirage;
import 'mitsubishi112.dart' as mitsubishi112;
import 'mitsubishi136.dart' as mitsubishi136;
import 'mitsubishi_ac.dart' as mitsubishi_ac;
import 'mitsubishi_heavy_152.dart' as mitsubishi_heavy_152;
import 'mitsubishi_heavy_88.dart' as mitsubishi_heavy_88;
import 'neoclima.dart' as neoclima;
import 'panasonic_ac.dart' as panasonic_ac;
import 'panasonic_ac32.dart' as panasonic_ac32;
import 'rc5.dart' as rc5;
import 'rc5x.dart' as rc5x;
import 'rc6.dart' as rc6;
import 'rc6a.dart' as rc6a;
import 'rhoss.dart' as rhoss;
import 'samsung_ac.dart' as samsung_ac;
import 'sanyo_ac.dart' as sanyo_ac;
import 'sanyo_ac152.dart' as sanyo_ac152;
import 'sanyo_ac88.dart' as sanyo_ac88;
import 'sharp_ac.dart' as sharp_ac;
import 'tcl112ac.dart' as tcl112ac;
import 'tcl96ac.dart' as tcl96ac;
import 'technibel_ac.dart' as technibel_ac;
import 'teco.dart' as teco;
import 'teknopoint.dart' as teknopoint;
import 'toshiba_ac.dart' as toshiba_ac;
import 'transcold.dart' as transcold;
import 'trotec.dart' as trotec;
import 'trotec_3550.dart' as trotec_3550;
import 'truma.dart' as truma;
import 'vestel_ac.dart' as vestel_ac;
import 'voltas.dart' as voltas;
import 'whirlpool_ac.dart' as whirlpool_ac;
import 'york.dart' as york;

const statefulCodecs = <String, StatefulEncoder>{
  'AIRTON': airton.encodeState,
  'AIRWELL': airwell.encodeState,
  'AMCOR': amcor.encodeState,
  'ARGO': argo.encodeState,
  'ARRIS': arris.encodeState,
  'BLUESTARHEAVY': bluestarheavy.encodeState,
  'BOSCH144': bosch144.encodeState,
  'CARRIER_AC128': carrier_ac128.encodeState,
  'CARRIER_AC64': carrier_ac64.encodeState,
  'CARRIER_AC84': carrier_ac84.encodeState,
  'COOLIX': coolix.encodeState,
  'COOLIX48': coolix48.encodeState,
  'CORONA_AC': corona_ac.encodeState,
  'DAIKIN': daikin.encodeState,
  'DAIKIN128': daikin128.encodeState,
  'DAIKIN152': daikin152.encodeState,
  'DAIKIN160': daikin160.encodeState,
  'DAIKIN176': daikin176.encodeState,
  'DAIKIN2': daikin2.encodeState,
  'DAIKIN200': daikin200.encodeState,
  'DAIKIN216': daikin216.encodeState,
  'DAIKIN312': daikin312.encodeState,
  'DAIKIN64': daikin64.encodeState,
  'DELONGHI_AC': delonghi_ac.encodeState,
  'ECOCLIM': ecoclim.encodeState,
  'ELECTRA_AC': electra_ac.encodeState,
  'EUROM': eurom.encodeState,
  'FUJITSU_AC': fujitsu_ac.encodeState,
  'GOODWEATHER': goodweather.encodeState,
  'GREE': gree.encodeState,
  'HAIER_AC': haier_ac.encodeState,
  'HAIER_AC160': haier_ac160.encodeState,
  'HAIER_AC176': haier_ac176.encodeState,
  'HAIER_AC_YRW02': haier_ac_yrw02.encodeState,
  'HITACHI_AC': hitachi_ac.encodeState,
  'HITACHI_AC1': hitachi_ac1.encodeState,
  'HITACHI_AC2': hitachi_ac2.encodeState,
  'HITACHI_AC264': hitachi_ac264.encodeState,
  'HITACHI_AC296': hitachi_ac296.encodeState,
  'HITACHI_AC3': hitachi_ac3.encodeState,
  'HITACHI_AC344': hitachi_ac344.encodeState,
  'HITACHI_AC424': hitachi_ac424.encodeState,
  'KELON': kelon.encodeState,
  'KELON168': kelon168.encodeState,
  'KELVINATOR': kelvinator.encodeState,
  'LEGOPF': legopf.encodeState,
  'LG': lg.encodeState,
  'LG2': lg2.encodeState,
  'MARANTZ': marantz.encodeState,
  'METZ': metz.encodeState,
  'MIDEA': midea.encodeState,
  'MIRAGE': mirage.encodeState,
  'MITSUBISHI112': mitsubishi112.encodeState,
  'MITSUBISHI136': mitsubishi136.encodeState,
  'MITSUBISHI_AC': mitsubishi_ac.encodeState,
  'MITSUBISHI_HEAVY_152': mitsubishi_heavy_152.encodeState,
  'MITSUBISHI_HEAVY_88': mitsubishi_heavy_88.encodeState,
  'NEOCLIMA': neoclima.encodeState,
  'PANASONIC_AC': panasonic_ac.encodeState,
  'PANASONIC_AC32': panasonic_ac32.encodeState,
  'RC5': rc5.encodeState,
  'RC5X': rc5x.encodeState,
  'RC6': rc6.encodeState,
  'RC6A': rc6a.encodeState,
  'RHOSS': rhoss.encodeState,
  'SAMSUNG_AC': samsung_ac.encodeState,
  'SANYO_AC': sanyo_ac.encodeState,
  'SANYO_AC152': sanyo_ac152.encodeState,
  'SANYO_AC88': sanyo_ac88.encodeState,
  'SHARP_AC': sharp_ac.encodeState,
  'TCL112AC': tcl112ac.encodeState,
  'TCL96AC': tcl96ac.encodeState,
  'TECHNIBEL_AC': technibel_ac.encodeState,
  'TECO': teco.encodeState,
  'TEKNOPOINT': teknopoint.encodeState,
  'TOSHIBA_AC': toshiba_ac.encodeState,
  'TRANSCOLD': transcold.encodeState,
  'TROTEC': trotec.encodeState,
  'TROTEC_3550': trotec_3550.encodeState,
  'TRUMA': truma.encodeState,
  'VESTEL_AC': vestel_ac.encodeState,
  'VOLTAS': voltas.encodeState,
  'WHIRLPOOL_AC': whirlpool_ac.encodeState,
  'YORK': york.encodeState,
};
