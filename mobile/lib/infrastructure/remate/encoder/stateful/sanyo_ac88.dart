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
  'verticalSwing',
  'turbo',
  'sleep',
  'onTimerEnabled',
  'offTimerEnabled',
  'filter',
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  final mode = target.choice('mode', const {
    'auto': 0,
    'feel cool': 1,
    'cool': 2,
    'feel heat': 3,
    'heat': 4,
    'fan': 5,
  });
  final fan = target.choice('fanSpeed', const {
    'auto': 0,
    'low': 1,
    'medium': 2,
    'high': 3,
  });
  final bytes = [
    0xaa,
    0x55,
    fan | (mode << 4) | (bit(target.flag('power')) << 7),
    target.whole('temperature') |
        (bit(target.flag('filter')) << 5) |
        (bit(target.flag('verticalSwing')) << 6),
    0,
    0,
    0,
    1,
    0,
    0,
    (bit(target.flag('turbo')) << 3) |
        (bit(target.flag('onTimerEnabled')) << 4) |
        (bit(target.flag('offTimerEnabled')) << 5) |
        (bit(target.flag('sleep')) << 6),
  ];
  final writer = PulseWriter();
  const timing = FrameTiming(5400, 2000, 500, 1500, 500, 750, 500, 3675);
  for (var frame = 0; frame < 3; frame++) {
    timing.writeBytes(writer, bytes);
  }
  writer.space(100000);
  return writer.finish();
}
