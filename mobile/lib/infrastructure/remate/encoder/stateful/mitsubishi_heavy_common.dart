import '../utils/pulse_writer.dart';
import '../utils/state_input.dart';
import '../utils/frame.dart';

// IRremoteESP8266 ir_MitsubishiHeavy.cpp and ir_MitsubishiHeavy.h.
List<int> encodeMitsubishiHeavy(
  Map<String, Object?> target, {
  required bool longFrame,
}) {
  final data = List<int>.filled(longFrame ? 19 : 11, 0);
  data.setAll(0, [0xAD, 0x51, 0x3C, longFrame ? 0xE5 : 0xD9]);
  final mode = target.choice('mode', {
    'auto': 0,
    'cool': 1,
    'dry': 2,
    'fan': 3,
    'heat': 4,
  });
  final power = target.flagBit('power');
  final temp = target.units('temperature', 17, 31) - 17;
  final clean = target.flagBit('clean');
  final swing3d = target.flagBit('threeDimensionalSwing');
  final turbo = target.flagBit('turbo');
  final econo = target.flagBit('econo');
  final turboFan = longFrame ? 8 : 6;
  final econoFan = longFrame ? 6 : 7;
  var fan = target.choice('fanSpeed', {
    'auto': 0,
    'low': longFrame ? 1 : 2,
    'medium': longFrame ? 2 : 3,
    'high': longFrame ? 3 : 4,
    if (longFrame) 'maximum': 4,
    'turbo': turboFan,
    'economy': econoFan,
  });
  if ((turbo == 1 && (econo == 1 || fan == econoFan)) ||
      (econo == 1 && fan == turboFan)) {
    throw ArgumentError(
      'Turbo and economy share the Mitsubishi Heavy fan setting',
    );
  }
  if (turbo == 1) fan = turboFan;
  if (econo == 1) fan = econoFan;
  final vertical = target.choice(
    'verticalSwing',
    longFrame
        ? {
            'off': 6,
            'auto': 0,
            'highest': 1,
            'high': 2,
            'middle': 3,
            'low': 4,
            'lowest': 5,
          }
        : {
            'off': 0,
            'auto': 4,
            'highest': 6,
            'high': 1,
            'middle': 3,
            'low': 5,
            'lowest': 7,
          },
  );
  final horizontal = target.choice(
    'horizontalSwing',
    longFrame
        ? {
            'off': 8,
            'auto': 0,
            'leftmost': 1,
            'left': 2,
            'middle': 3,
            'right': 4,
            'rightmost': 5,
            'sweep right to left': 6,
            'sweep left to right': 7,
          }
        : {
            'off': 0,
            'auto': 8,
            'leftmost': 1,
            'left': 5,
            'middle': 9,
            'right': 13,
            'rightmost': 2,
            'sweep right to left': 10,
            'sweep left to right': 6,
            '3d': 14,
          },
  );
  if (longFrame) {
    data[5] =
        mode |
        (power << 3) |
        (clean << 5) |
        ((clean | target.flagBit('filter')) << 6);
    data[7] = temp;
    data[9] = fan;
    data[11] = (swing3d << 1) | (swing3d << 4) | (vertical << 5);
    data[13] = horizontal;
    data[15] = (target.flagBit('silent') << 7) | (target.flagBit('night') << 6);
    data[17] = 0x80;
  } else {
    final swing = swing3d == 1 ? 14 : horizontal;
    data[5] =
        ((vertical & 1) << 1) |
        ((swing & 3) << 2) |
        (clean << 5) |
        ((swing >> 2) << 6);
    data[7] = ((vertical >> 1) << 3) | (fan << 5);
    data[9] = mode | (power << 3) | (temp << 4);
  }
  for (var i = 3; i < data.length; i += 2) {
    data[i + 1] = data[i] ^ 0xFF;
  }
  final writer = PulseWriter();
  appendFrame(
    writer,
    data,
    headerMark: 3140,
    headerSpace: 1630,
    bitMark: 370,
    oneSpace: 420,
    zeroSpace: 1220,
  );
  return writer.finish();
}
