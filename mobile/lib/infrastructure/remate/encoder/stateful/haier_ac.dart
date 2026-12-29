import 'haier_common.dart';
import '../utils/state_input.dart';
import '../utils/frame.dart';
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

// IRremoteESP8266 ir_Haier.cpp and ir_Haier.h.
const supportedStates = <String>{
  'power',
  'temperature',
  'mode',
  'fanSpeed',
  'verticalSwing',
  'clock',
  'onTimer',
  'offTimer',
  'onTimerEnabled',
  'offTimerEnabled',
  'sleep',
  'health',
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  final power = target.flagBit('power');
  final temperature = target.units('temperature', 16, 30);
  final mode = target.choice('mode', {
    'auto': 0,
    'cool': 1,
    'dry': 2,
    'heat': 3,
    'fan': 4,
  });
  final fan = target.choice('fanSpeed', {
    'auto': 0,
    'low': 3,
    'medium': 2,
    'high': 1,
  });
  final swing = target.choice('verticalSwing', {
    'off': 0,
    'up': 1,
    'down': 2,
    'change': 3,
  });
  final clock = target.units('clock', 0, 1439);
  final onTimer = target.units('onTimer', 0, 1439, fallback: 0);
  final offTimer = target.units('offTimer', 0, 1439, fallback: 720);
  final onEnabled = target.flagBit('onTimerEnabled');
  final offEnabled = target.flagBit('offTimerEnabled');
  var command = power;
  if (power == 1 && previous?['power'] != false) {
    if (changed(target, previous, 'mode', 'auto')) {
      command = 2;
    } else if (changed(target, previous, 'onTimerEnabled', false) ||
        changed(target, previous, 'offTimerEnabled', false) ||
        (onEnabled == 1 && changed(target, previous, 'onTimer', 0)) ||
        (offEnabled == 1 && changed(target, previous, 'offTimer', 720))) {
      command = onEnabled + offEnabled > 0 ? 9 : 10;
    } else if (changed(target, previous, 'verticalSwing', 'off')) {
      command = 13;
    } else if (changed(target, previous, 'sleep', false)) {
      command = 8;
    } else if (changed(target, previous, 'health', false)) {
      command = 12;
    } else if (changed(target, previous, 'fanSpeed', 'low')) {
      command = 3;
    } else if (previous?['temperature'] case final num old
        when old != temperature) {
      command = temperature > old ? 6 : 7;
    }
  }
  final data = <int>[
    0xA5,
    ((temperature - 16) << 4) | command,
    (swing << 6) | 0x20 | (clock ~/ 60),
    (onEnabled << 7) | (offEnabled << 6) | (clock % 60),
    (target.flagBit('health') << 5) | (offTimer ~/ 60),
    (fan << 6) | (offTimer % 60),
    (mode << 5) | (onTimer ~/ 60),
    (target.flagBit('sleep') << 6) | (onTimer % 60),
  ];
  data.add(byteSum(data));
  return emitHaier(data);
}
