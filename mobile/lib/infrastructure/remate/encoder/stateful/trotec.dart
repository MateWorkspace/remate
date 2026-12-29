import '../utils/frame.dart';
import '../utils/pulse_writer.dart';
import '../utils/state_input.dart';
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

const supportedStates = <String>{
  'mode',
  'fanSpeed',
  'power',
  'temperature',
  'sleep',
  'timer',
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
  });
  final fan = target.choice('fanSpeed', const {
    'low': 1,
    'medium': 2,
    'high': 3,
  });
  final hours = target.whole('timer') ~/ 60;
  final bytes = [
    0x12,
    0x34,
    mode | (bit(target.flag('power')) << 3) | (fan << 4),
    (target.whole('temperature') - 18) | (bit(target.flag('sleep')) << 7),
    0,
    // The pinned setTimer stores the hour count in its one-bit Timer field.
    (hours & 1) << 6,
    hours,
    0,
  ];
  bytes.add(byteSum(bytes.skip(2)));
  final writer = PulseWriter();
  const FrameTiming(
    5952,
    7364,
    592,
    1560,
    592,
    592,
    592,
    6184,
  ).writeBytes(writer, bytes);
  writer
    ..mark(592)
    ..space(1500);
  return writer.finish();
}
