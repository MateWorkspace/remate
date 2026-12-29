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
  'max',
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  final mode = target.choice('mode', const {
    'cool': 1,
    'heat': 2,
    'fan': 3,
    'dry': 4,
    'auto': 5,
  });
  final fan = target.choice('fanSpeed', const {
    'low': 1,
    'medium': 2,
    'high': 3,
    'auto': 4,
  });
  final max = target.flag('max');
  if (max && mode != 1 && mode != 2) {
    throw ArgumentError.value(true, 'max', 'AMCOR requires cool or heat mode');
  }
  final temperature = max ? (mode == 1 ? 12 : 32) : target.whole('temperature');
  final bytes = [
    1,
    mode | (fan << 4),
    temperature << 1,
    0,
    0,
    (target.flag('power') ? 3 : 12) << 4,
    (mode == 3 ? 0xc0 : 0) | (max ? 3 : 0),
  ];
  bytes.add(
    bytes.fold(0, (sum, byte) => sum + (byte >> 4) + (byte & 15)) & 0xff,
  );
  final writer = PulseWriter();
  const timing = FrameTiming(8200, 4200, 1500, 600, 600, 1500, 1900, 34300);
  timing.writeBytes(writer, bytes);
  timing.writeBytes(writer, bytes);
  return writer.finish();
}
