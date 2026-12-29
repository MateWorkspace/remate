import '../utils/frame.dart';
import '../utils/pulse_writer.dart';
import '../utils/state_input.dart';
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

const supportedStates = <String>{
  'power',
  'temperature',
  'mode',
  'fanSpeed',
  'powerToggle',
  'verticalSwing',
  'sleep',
  'superMode',
  'light',
  'clock',
  'onTimer',
  'offTimer',
  'onTimerEnabled',
  'offTimerEnabled',
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  final mode = target.choice('mode', const {
    'heat': 0,
    'auto': 1,
    'cool': 2,
    'dry': 3,
    'fan': 4,
  });
  final superMode = target.flag('superMode');
  final sleep = !superMode && mode != 1 && target.flag('sleep');
  final power = target.flag('power');
  final explicitlyToggle = target.flag('powerToggle');
  final powerAction = explicitlyToggle || previous?['power'] != power;
  final fan = superMode
      ? 4
      : (sleep
            ? 2
            : (mode == 1
                  ? 0
                  : target.choice('fanSpeed', const {
                      'auto': 0,
                      'minimum': 1,
                      'low': 2,
                      'medium': 3,
                      'high': 4,
                      'maximum': 5,
                    })));
  final basicFan = switch (fan) {
    1 || 2 => 3,
    3 => 2,
    4 || 5 => 1,
    _ => 0,
  };
  final temperature = superMode
      ? (mode == 0 ? 32 : 18)
      : (mode == 1 ? 23 : target.whole('temperature'));
  if (temperature > 31 && !superMode) {
    throw UnsupportedError(
      'Kelon168 uses a four-bit temperature offset and cannot represent 32 °C from its 16 °C baseline.',
    );
  }
  final command = switch (previous) {
    _ when powerAction => 1,
    _ when superMode != (previous?['superMode'] ?? false) => 4,
    _
        when target['onTimer'] != (previous?['onTimer'] ?? 0) ||
            target['onTimerEnabled'] !=
                (previous?['onTimerEnabled'] ?? false) =>
      5,
    _
        when target['offTimer'] != (previous?['offTimer'] ?? 0) ||
            target['offTimerEnabled'] !=
                (previous?['offTimerEnabled'] ?? false) =>
      0x1d,
    _ when target['sleep'] != (previous?['sleep'] ?? false) => 3,
    _ when target['verticalSwing'] != (previous?['verticalSwing'] ?? false) =>
      7,
    _ when target['fanSpeed'] != (previous?['fanSpeed'] ?? 'auto') => 0x11,
    _ when target['temperature'] != (previous?['temperature'] ?? 23) => 2,
    _ when target['light'] != (previous?['light'] ?? true) => 0,
    _ => mode == 1 ? 0x0d : 6,
  };
  final clock = target.whole('clock');
  final onTimer = target.whole('onTimer');
  final offTimer = target.whole('offTimer');
  final swing = target.flag('verticalSwing');
  final turnOn = explicitlyToggle && previous?['power'] is bool
      ? !(previous!['power'] as bool)
      : power;
  final bytes = [
    0x83,
    0x06,
    basicFan | (bit(powerAction) << 2) | (bit(sleep) << 3) | (bit(swing) << 7),
    // The reference stores the Super Heat value in the four-bit field,
    // wrapping the offset for 32 degrees to zero alongside both Super flags.
    (((temperature - 16) & 0xf) << 4) | (superMode && mode != 0 ? 2 : mode),
    0,
    superMode ? 0x90 : 0,
    0x80 | (clock ~/ 60) | (bit(!target.flag('light')) << 5),
    (clock % 60) | (bit(target.flag('offTimerEnabled')) << 7),
    (offTimer ~/ 60) | (bit(swing) << 6),
    (offTimer % 60) | (bit(target.flag('onTimerEnabled')) << 7),
    onTimer ~/ 60,
    onTimer % 60,
    0,
    0,
    0,
    command,
    bit(fan == 2 || fan == 4) << 1,
    0,
    0x28 | (bit(turnOn) << 4),
    0,
    0,
  ];
  bytes[13] = bytes.getRange(2, 12).fold(0, (sum, byte) => sum ^ byte);
  bytes[20] = bytes.getRange(14, 20).fold(0, (sum, byte) => sum ^ byte);
  final writer = PulseWriter();
  const FrameTiming(
    9000,
    4600,
    560,
    1680,
    560,
    600,
    560,
    8000,
  ).writeBytes(writer, bytes.take(6));
  const FrameTiming(
    0,
    0,
    560,
    1680,
    560,
    600,
    560,
    8000,
  ).writeBytes(writer, bytes.getRange(6, 14));
  const FrameTiming(
    0,
    0,
    560,
    1680,
    560,
    600,
    560,
    200000,
  ).writeBytes(writer, bytes.skip(14));
  return writer.finish();
}
