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
  'clock',
  'onTimer',
  'offTimer',
  'onTimerEnabled',
  'offTimerEnabled',
  'light',
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  // The seeded 18–32 degree range follows the DG11J1-3A/04 profile.
  final requestedMode = target.choice('mode', const {
    'heat': 0,
    'auto': 1,
    'cool': 2,
    'dry': 3,
    'fan': 4,
  });
  final superMode = target.flag('superMode');
  final sleep = !superMode && requestedMode != 1 && target.flag('sleep');
  final explicitToggle = target.flag('powerToggle');
  if (target['power'] is bool &&
      previous?['power'] is! bool &&
      !explicitToggle) {
    throw UnsupportedError(
      'Whirlpool needs the previous power state to set absolute power. The remote only sends a toggle.',
    );
  }
  final powerToggle =
      explicitToggle ||
      (target['power'] != null && target['power'] != previous?['power']);
  final fan = superMode
      ? 1
      : (sleep
            ? 3
            : (requestedMode == 1
                  ? 0
                  : target.choice('fanSpeed', const {
                      'auto': 0,
                      'high': 1,
                      'medium': 2,
                      'low': 3,
                    })));
  final mode = superMode && requestedMode != 0 ? 2 : requestedMode;
  final temperature = superMode
      ? (mode == 0 ? 32 : 18)
      : (mode == 1 ? 23 : target.whole('temperature'));
  final command = switch (previous) {
    _ when powerToggle => 1,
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
    _ when target['temperature'] != (previous?['temperature'] ?? 25) => 2,
    _ when target['light'] != (previous?['light'] ?? true) => 0,
    _ => 6,
  };
  final clock = target.whole('clock');
  final onTimer = target.whole('onTimer');
  final offTimer = target.whole('offTimer');
  final swing = target.flag('verticalSwing');
  final bytes = [
    0x83,
    0x06,
    fan | (bit(powerToggle) << 2) | (bit(sleep) << 3) | (bit(swing) << 7),
    ((temperature - 18) << 4) | mode,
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
    0,
    0,
    0,
    0,
    0,
  ];
  bytes[13] = bytes.getRange(2, 12).fold(0, (sum, byte) => sum ^ byte);
  bytes[20] = bytes.getRange(14, 20).fold(0, (sum, byte) => sum ^ byte);
  final writer = PulseWriter();
  const FrameTiming(
    8950,
    4484,
    597,
    1649,
    597,
    533,
    597,
    7920,
  ).writeBytes(writer, bytes.take(6));
  const FrameTiming(
    0,
    0,
    597,
    1649,
    597,
    533,
    597,
    7920,
  ).writeBytes(writer, bytes.getRange(6, 14));
  const FrameTiming(
    0,
    0,
    597,
    1649,
    597,
    533,
    597,
    100000,
  ).writeBytes(writer, bytes.skip(14));
  return writer.finish();
}
