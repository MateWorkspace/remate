import '../utils/pulse_writer.dart';
import 'daikin.dart';
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

const supportedStates = <String>{
  ...daikinCore,
  'verticalSwing',
  'horizontalSwing',
  'clock',
  'onTimer',
  'offTimer',
  'sleepTimer',
  'onTimerEnabled',
  'offTimerEnabled',
  'sleepTimerEnabled',
  'freshAir',
  'freshAirHigh',
  'mold',
  'clean',
  'eyeAuto',
  'powerful',
  'quiet',
  'eye',
  'econo',
  'purify',
  'humidity',
  'light',
  'beep',
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  return encodeDaikinExtended(target, extendedTemperature: false);
}

// DAIKIN2 and DAIKIN312 share the timer layout and most settings.
List<int> encodeDaikinExtended(
  Map<String, Object?> target, {
  required bool extendedTemperature,
}) {
  final fields = DaikinFields(target);
  final mode = fields.mode;
  final power = fields.flag('power');
  final powerful = fields.flag('powerful');
  final quiet = fields.flag('quiet', 0x20);
  final econo = fields.flag('econo', 4);
  if (powerful != 0 && (quiet != 0 || econo != 0)) {
    throw ArgumentError('Daikin powerful conflicts with quiet and econo');
  }
  final clock = fields.number('clock', 0, 1439);
  final on = fields.flag('onTimerEnabled', 2);
  final off = fields.flag('offTimerEnabled', 4);
  final sleep = fields.flag('sleepTimerEnabled', 0x20);
  if (on != 0 && sleep != 0) {
    throw ArgumentError('Daikin sleep and on timers share one time field');
  }
  final onTime = sleep != 0
      ? fields.number('sleepTimer', 0, 1439)
      : on != 0
      ? fields.number('onTimer', 0, 1439)
      : 0x600;
  final offTime = off != 0 ? fields.number('offTimer', 0, 1439) : 0x600;
  final humidity = fields.number('humidity', 0, 255);
  final validHumidity = switch (mode) {
    2 => const {0, 50, 55, 60, 255},
    4 => const {0, 40, 45, 50, 255},
    _ => const {0},
  };
  if (!validHumidity.contains(humidity)) {
    throw ArgumentError.value(
      humidity,
      'humidity',
      'Incompatible with the selected Daikin mode',
    );
  }
  final minimum = mode == 3 ? 18 : 10;
  final temperature = humidity != 0
      ? 64
      : extendedTemperature
      ? fields.halfTemperature(minimum)
      : fields.number('temperature', minimum, 32) << 1;

  final light = fields.option('light', const {'bright': 1, 'dim': 2, 'off': 3});
  final beep = fields.option('beep', const {'quiet': 1, 'loud': 2, 'off': 3});
  final vertical = target['verticalSwing'] == null && !extendedTemperature
      ? 0xe
      : fields.option('verticalSwing', {
          'highest': 1,
          'high': 2,
          'uppermiddle': 3,
          'lowermiddle': 4,
          'low': 5,
          'lowest': 6,
          'breeze': 12,
          'circulate': 13,
          'off': extendedTemperature ? 0 : 14,
          'auto': 15,
        });
  final horizontal = fields.option(
    'horizontalSwing',
    extendedTemperature
        ? const {'off': 0, 'auto': 15}
        : const {
            'wide': 0xa3,
            'fullleft': 0xa8,
            'left': 0xa9,
            'middle': 0xaa,
            'right': 0xab,
            'fullright': 0xac,
            'auto': 0xbe,
            'off': 0xbf,
          },
  );

  final flags =
      fields.flag('eye', 2) | econo | fields.flag('purify', 0x10) | sleep;
  final build = [
    0x11,
    0xda,
    0x27,
    0,
    extendedTemperature ? 2 : 1,
    clock & 0xff,
    (extendedTemperature ? 0x60 : 0x40) | ((power ^ 1) << 7) | (clock >> 8),
    (beep << 6) | (extendedTemperature ? 0x18 : (light << 4)),
    fields.flag('freshAir') |
        fields.flag('freshAirHigh', 0x80) |
        fields.flag('mold', 8) |
        (extendedTemperature ? 0x64 : fields.flag('clean', 0x20)),
    extendedTemperature ? 6 : 0x0c,
    extendedTemperature ? 0 : 0x80,
    extendedTemperature ? 0 : 4,
    extendedTemperature ? light : 0xb0,
    extendedTemperature ? 0 : (0x16 | fields.flag('eyeAuto', 0x80)),
    extendedTemperature ? fields.flag('clean', 0x10) : 0x24,
    0,
    0,
    extendedTemperature ? 0 : horizontal,
    extendedTemperature ? 0 : (0xd0 | vertical),
    0,
    0x11,
    0xda,
    0x27,
    0,
    0,
    8 | (mode << 4) | power | on | off,
    temperature | (humidity != 0 ? 0x80 : 0),
    humidity,
    (fields.fan << 4) | (extendedTemperature ? vertical : 0),
    extendedTemperature ? horizontal : 0,
    onTime & 0xff,
    (onTime >> 8) | ((offTime & 0xf) << 4),
    offTime >> 4,
    powerful | quiet,
    0,
    extendedTemperature ? 0xc5 : 0xc1,
    extendedTemperature ? flags | fields.flag('eyeAuto', 8) : 0x80 | flags,
    extendedTemperature ? 8 : 0x60,
    0,
  ];

  final writer = PulseWriter();
  if (extendedTemperature) {
    const timing = DaikinTiming(3518, 1688, 453, 1275, 414, 35512);
    timing.preamble(writer, pause: 25100);
    timing.send(writer, build, [20, 19]);
  } else {
    writer
      ..mark(10024)
      ..space(25180);
    const DaikinTiming(
      3500,
      1728,
      460,
      1270,
      420,
      35204,
    ).send(writer, build, [20, 19]);
  }
  return writer.finish();
}
