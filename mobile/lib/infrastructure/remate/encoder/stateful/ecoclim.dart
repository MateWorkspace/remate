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
  'sensorTemperature',
  'clock',
  'onTimer',
  'offTimer',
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
    'fan': 4,
    'heat': 5,
    'sleep': 7,
  });
  final fan = target.choice('fanSpeed', const {
    'low': 0,
    'medium': 1,
    'high': 2,
    'auto': 3,
  });
  final clock = target.whole('clock');
  final bytes = [
    target.whole('sensorTemperature') - 5,
    (mode << 5) | (target.whole('temperature') - 5),
    (clock >> 8) | (fan << 4) | (bit(target.flag('power')) << 6),
    clock & 0xff,
    _timer(target.whole('onTimer')),
    _timer(target.whole('offTimer')),
    0x02,
  ];
  final writer = PulseWriter();
  const timing = FrameTiming(5730, 1935, 440, 1739, 440, 637, 0, 0);
  for (var section = 0; section < 3; section++) {
    timing.writeBytes(writer, bytes, lsbFirst: false);
  }
  writer
    ..mark(7820)
    ..space(100000);
  return writer.finish();
}

// The seed uses zero as the initial timer value. Keep the sender's disabled
// timer in that case, since the state map has no separate enable field.
int _timer(int minutes) =>
    minutes == 0 ? 0xff : ((minutes ~/ 60) << 3) | (minutes % 60) ~/ 10;
