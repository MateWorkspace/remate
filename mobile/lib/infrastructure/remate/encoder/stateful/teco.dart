import '../utils/frame.dart';
import '../utils/pulse_writer.dart';
import '../utils/state_input.dart';
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

const supportedStates = <String>{
  'mode',
  'power',
  'fanSpeed',
  'swing',
  'sleep',
  'temperature',
  'timer',
  'humid',
  'light',
  'save',
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  final mode = target.choice('mode', const {
    'auto': 0,
    'cool': 1,
    'dry': 2,
    'fan': 3,
    'heat': 4,
  });
  final fan = target.choice('fanSpeed', const {
    'auto': 0,
    'low': 1,
    'medium': 2,
    'high': 3,
  });
  final minutes = target.whole('timer');
  final hours = minutes ~/ 60;
  final word =
      mode |
      (bit(target.flag('power')) << 3) |
      (fan << 4) |
      (bit(target.flag('swing')) << 6) |
      (bit(target.flag('sleep')) << 7) |
      ((target.whole('temperature') - 16) << 8) |
      (bit(minutes % 60 == 30) << 12) |
      ((hours ~/ 10) << 13) |
      (bit(minutes > 0) << 15) |
      ((hours % 10) << 16) |
      (bit(target.flag('humid')) << 20) |
      (bit(target.flag('light')) << 21) |
      (bit(target.flag('save')) << 23) |
      (0x50 << 24) |
      (0x02 << 32);
  final writer = PulseWriter();
  const FrameTiming(
    9000,
    4440,
    620,
    1650,
    620,
    580,
    620,
    100000,
  ).writeWord(writer, word, 35);
  return writer.finish();
}
