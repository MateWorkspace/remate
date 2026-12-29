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
  'quiet',
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  final power = target.flag('power');
  final mode = power
      ? target.choice('mode', const {'auto': 0, 'cool': 2, 'fan': 3})
      : 3;
  final quiet = target.flag('quiet');
  if (quiet && mode != 2) {
    throw ArgumentError.value(
      true,
      'quiet',
      'Truma requires powered cool mode',
    );
  }
  final fan = quiet
      ? 3
      : target.choice('fanSpeed', const {'high': 4, 'medium': 5, 'low': 6});
  final bytes = [
    0x81,
    0xc0 | (fan << 3) | (bit(!power) << 2) | mode,
    0xe0 | (target.whole('temperature') - 10),
    0xff,
    0xff,
    0xff,
  ];
  bytes.add(byteSum(bytes, 5));
  final writer = PulseWriter()
    ..mark(20200)
    ..space(1000);
  const FrameTiming(
    1800,
    630,
    600,
    630,
    1200,
    630,
    600,
    100000,
  ).writeBytes(writer, bytes);
  return writer.finish();
}
