import '../utils/codec.dart';
import 'aiwa_rc_t501.dart' as aiwa_rc_t501;
import 'apple.dart' as apple;
import 'bang_olufsen.dart' as bang_olufsen;
import 'bose.dart' as bose;
import 'bosewave.dart' as bosewave;
import 'carrier_ac.dart' as carrier_ac;
import 'carrier_ac40.dart' as carrier_ac40;
import 'climabutler.dart' as climabutler;
import 'denon.dart' as denon;
import 'dish.dart' as dish;
import 'doshisha.dart' as doshisha;
import 'elitescreens.dart' as elitescreens;
import 'epson.dart' as epson;
import 'fast.dart' as fast;
import 'gicable.dart' as gicable;
import 'globalcache.dart' as globalcache;
import 'gorenje.dart' as gorenje;
import 'hob2hood.dart' as hob2hood;
import 'inax.dart' as inax;
import 'jvc.dart' as jvc;
import 'kaseikyo.dart' as kaseikyo;
import 'kaseikyo_denon.dart' as kaseikyo_denon;
import 'kaseikyo_jvc.dart' as kaseikyo_jvc;
import 'kaseikyo_mitsubishi.dart' as kaseikyo_mitsubishi;
import 'kaseikyo_sharp.dart' as kaseikyo_sharp;
import 'lasertag.dart' as lasertag;
import 'lutron.dart' as lutron;
import 'magiquest.dart' as magiquest;
import 'midea24.dart' as midea24;
import 'milestag2.dart' as milestag2;
import 'mitsubishi.dart' as mitsubishi;
import 'mitsubishi2.dart' as mitsubishi2;
import 'multibrackets.dart' as multibrackets;
import 'mwm.dart' as mwm;
import 'nec.dart' as nec;
import 'nec2.dart' as nec2;
import 'nec_like.dart' as nec_like;
import 'nikai.dart' as nikai;
import 'onkyo.dart' as onkyo;
import 'openlasir.dart' as openlasir;
import 'panasonic.dart' as panasonic;
import 'pioneer.dart' as pioneer;
import 'pronto.dart' as pronto;
import 'pulse_distance.dart' as pulse_distance;
import 'pulse_width.dart' as pulse_width;
import 'raw.dart' as raw;
import 'rcmm.dart' as rcmm;
import 'samsung.dart' as samsung;
import 'samsung36.dart' as samsung36;
import 'samsung48.dart' as samsung48;
import 'samsunglg.dart' as samsunglg;
import 'sanyo.dart' as sanyo;
import 'sanyo_lc7461.dart' as sanyo_lc7461;
import 'sharp.dart' as sharp;
import 'sherwood.dart' as sherwood;
import 'sony.dart' as sony;
import 'sony_38k.dart' as sony_38k;
import 'symphony.dart' as symphony;
import 'toto.dart' as toto;
import 'velux.dart' as velux;
import 'whynter.dart' as whynter;
import 'wowwee.dart' as wowwee;
import 'xmp.dart' as xmp;
import 'zepeal.dart' as zepeal;

const statelessCodecs = <String, StatelessEncoder>{
  'AIWA_RC_T501': aiwa_rc_t501.encodeButton,
  'APPLE': apple.encodeButton,
  'BANG_OLUFSEN': bang_olufsen.encodeButton,
  'BOSE': bose.encodeButton,
  'BOSEWAVE': bosewave.encodeButton,
  'CARRIER_AC': carrier_ac.encodeButton,
  'CARRIER_AC40': carrier_ac40.encodeButton,
  'CLIMABUTLER': climabutler.encodeButton,
  'DENON': denon.encodeButton,
  'DISH': dish.encodeButton,
  'DOSHISHA': doshisha.encodeButton,
  'ELITESCREENS': elitescreens.encodeButton,
  'EPSON': epson.encodeButton,
  'FAST': fast.encodeButton,
  'GICABLE': gicable.encodeButton,
  'GLOBALCACHE': globalcache.encodeButton,
  'GORENJE': gorenje.encodeButton,
  'HOB2HOOD': hob2hood.encodeButton,
  'INAX': inax.encodeButton,
  'JVC': jvc.encodeButton,
  'KASEIKYO': kaseikyo.encodeButton,
  'KASEIKYO_DENON': kaseikyo_denon.encodeButton,
  'KASEIKYO_JVC': kaseikyo_jvc.encodeButton,
  'KASEIKYO_MITSUBISHI': kaseikyo_mitsubishi.encodeButton,
  'KASEIKYO_SHARP': kaseikyo_sharp.encodeButton,
  'LASERTAG': lasertag.encodeButton,
  'LUTRON': lutron.encodeButton,
  'MAGIQUEST': magiquest.encodeButton,
  'MIDEA24': midea24.encodeButton,
  'MILESTAG2': milestag2.encodeButton,
  'MITSUBISHI': mitsubishi.encodeButton,
  'MITSUBISHI2': mitsubishi2.encodeButton,
  'MULTIBRACKETS': multibrackets.encodeButton,
  'MWM': mwm.encodeButton,
  'NEC': nec.encodeButton,
  'NEC2': nec2.encodeButton,
  'NEC_LIKE': nec_like.encodeButton,
  'NIKAI': nikai.encodeButton,
  'ONKYO': onkyo.encodeButton,
  'OPENLASIR': openlasir.encodeButton,
  'PANASONIC': panasonic.encodeButton,
  'PIONEER': pioneer.encodeButton,
  'PRONTO': pronto.encodeButton,
  'PULSE_DISTANCE': pulse_distance.encodeButton,
  'PULSE_WIDTH': pulse_width.encodeButton,
  'RAW': raw.encodeButton,
  'RCMM': rcmm.encodeButton,
  'SAMSUNG': samsung.encodeButton,
  'SAMSUNG36': samsung36.encodeButton,
  'SAMSUNG48': samsung48.encodeButton,
  'SAMSUNGLG': samsunglg.encodeButton,
  'SANYO': sanyo.encodeButton,
  'SANYO_LC7461': sanyo_lc7461.encodeButton,
  'SHARP': sharp.encodeButton,
  'SHERWOOD': sherwood.encodeButton,
  'SONY': sony.encodeButton,
  'SONY_38K': sony_38k.encodeButton,
  'SYMPHONY': symphony.encodeButton,
  'TOTO': toto.encodeButton,
  'VELUX': velux.encodeButton,
  'WHYNTER': whynter.encodeButton,
  'WOWWEE': wowwee.encodeButton,
  'XMP': xmp.encodeButton,
  'ZEPEAL': zepeal.encodeButton,
};
