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
  'horizontalSwing',
  'turbo',
  'quiet',
  'clean',
  'lightToggle',
  'iFeel',
  'sensorUpdate',
  'sensorTemperature',
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  final temperature = target['temperature'] == null
      ? 0
      : target.whole('temperature') - 8;
  final fan = target['fanSpeed'] == null
      ? 0
      : target.choice('fanSpeed', const {
          'auto': 5,
          'low': 3,
          'medium': 2,
          'high': 1,
        });
  final mode = target.choice('mode', const {
    'auto': 0,
    'cool': 1,
    'dry': 2,
    'heat': 4,
    'fan': 6,
  });
  final iFeel = target.flag('iFeel');
  final sensorUpdate = target.flag('sensorUpdate');
  final sensor = switch (target['sensorTemperature']) {
    null when iFeel || sensorUpdate => 0x4a,
    null => 0,
    _ => target.whole('sensorTemperature') + 0x4a,
  };
  final bytes = [
    0xc3,
    (temperature << 3) | (target.flag('verticalSwing') ? 0 : 7),
    target.flag('horizontalSwing') ? 0 : 0xe0,
    bit(sensorUpdate) << 6,
    fan << 5,
    (bit(target.flag('quiet')) << 7) | (bit(target.flag('turbo')) << 6),
    (mode << 5) | (bit(iFeel) << 3),
    sensor,
    0,
    (bit(target.flag('power')) << 5) | (bit(target.flag('clean')) << 2),
    0,
    target.flag('lightToggle') ? 0x15 : 0x08,
  ];
  bytes.add(byteSum(bytes));
  final writer = PulseWriter();
  const FrameTiming(
    9166,
    4470,
    646,
    1647,
    646,
    547,
    646,
    100000,
  ).writeBytes(writer, bytes);
  return writer.finish();
}
