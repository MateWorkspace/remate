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
  'temperatureUnit',
  'sleep',
  'verticalSwing',
  'timer',
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  final mode = target.choice('mode', const {
    'cool': 1,
    'dry': 2,
    'fan': 4,
    'heat': 8,
  });
  final fan = mode == 2
      ? 1
      : target.choice('fanSpeed', const {'low': 1, 'medium': 2, 'high': 4});
  final fahrenheit =
      target.choice('temperatureUnit', const {'Celsius': 0, 'Fahrenheit': 1}) ==
      1;
  final celsius = target.whole('temperature');
  final temperature = fahrenheit
      ? (celsius * 1.8 + 32).round().clamp(61, 88)
      : celsius;
  final timerHours = target.whole('timer') ~/ 60;
  final bytes = [
    0x18,
    mode | (bit(target.flag('power')) << 7),
    fan |
        (bit(target.flag('sleep')) << 4) |
        (bit(target.flag('verticalSwing')) << 5) |
        (bit(fahrenheit) << 6) |
        (bit(timerHours > 0) << 7),
    temperature,
    timerHours,
    0,
  ];
  bytes.add(-byteSum(bytes.skip(1).take(4)) & 0xff);
  final writer = PulseWriter();
  const FrameTiming(
    8836,
    4380,
    523,
    1696,
    523,
    564,
    523,
    100000,
  ).writeBytes(writer, bytes, lsbFirst: false);
  return writer.finish();
}
