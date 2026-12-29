import '../utils/frame.dart';
import '../utils/pulse_writer.dart';
import '../utils/state_input.dart';
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

const supportedStates = <String>{
  'mode',
  'power',
  'fanSpeed',
  'turbo',
  'temperature',
  'verticalSwing',
  'econo',
  'sleep',
  'health',
  'light',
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
  final power = target.flag('power');
  final turbo = target.flag('turbo');
  final fan = turbo
      ? 5
      : target.choice('fanSpeed', const {
          'auto': 0,
          'minimum': 1,
          'low': 2,
          'medium': 3,
          'high': 4,
          'maximum': 5,
        });
  final temperature = mode == 0 ? 31 : target.whole('temperature');
  final bytes = [
    0xd3,
    0x11,
    mode | (bit(power) << 3) | (fan << 4) | (bit(turbo) << 7),
    temperature - 16,
    bit(target.flag('verticalSwing')),
    bit(mode == 1 && target.flag('econo')) |
        (bit(mode != 0 && mode != 3 && target.flag('sleep')) << 1) |
        (bit(mode != 0 || !power) << 2) |
        (bit(mode == 4 && power) << 4) |
        (bit(target.flag('health')) << 6) |
        (bit(target.flag('light')) << 7),
  ];
  bytes.add(((0x7f - byteSum(bytes)) & 0xff) ^ 0x2c);
  final writer = PulseWriter();
  const FrameTiming(
    6630,
    3350,
    400,
    1260,
    400,
    430,
    400,
    100000,
  ).writeBytes(writer, bytes);
  return writer.finish();
}
