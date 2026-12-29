import '../utils/frame.dart';
import '../utils/pulse_writer.dart';
import '../utils/state_input.dart';
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

const supportedStates = <String>{
  'temperature',
  'mode',
  'fanSpeed',
  'swing',
  'power',
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  final mode = target.choice('mode', const {
    'heat': 1,
    'cool': 2,
    'dry': 3,
    'fan': 4,
    'auto': 5,
  });
  final fan = target.choice('fanSpeed', const {
    'auto': 0,
    'low': 1,
    'medium': 2,
    'high': 3,
  });
  final bytes = [
    0xaa,
    target.whole('temperature') - 16,
    0x60,
    0,
    (mode << 4) | fan,
    ((target.flag('power') ? 2 : 1) << 6) | bit(target.flag('swing')),
    0x54,
    0,
    0,
    0,
    0,
  ];
  bytes.add(byteSum(bytes));
  final writer = PulseWriter();
  const FrameTiming(
    3042,
    4248,
    648,
    1545,
    648,
    457,
    648,
    457,
  ).writeBytes(writer, bytes);
  writer
    ..mark(648)
    ..space(100000);
  return writer.finish();
}
