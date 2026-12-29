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
  'sleep',
  'sensorTemperature',
  'offTimer',
  'beep',
  'iFeel',
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  final mode = target.choice('mode', const {
    'auto': 4,
    'cool': 2,
    'dry': 3,
    'heat': 1,
  });
  final fan = target.choice('fanSpeed', const {
    'auto': 0,
    'low': 2,
    'medium': 3,
    'high': 1,
  });
  final swing = target.choice('verticalSwing', const {
    'auto': 0,
    'lowest': 2,
    'low': 3,
    'lower middle': 4,
    'upper middle': 5,
    'high': 6,
    'highest': 7,
  });
  final offHours = target.whole('offTimer') ~/ 60;
  final bytes = [
    0x6a,
    0x60 | (target.whole('temperature') - 4),
    (target.whole('sensorTemperature') - 4) |
        (bit(!target.flag('iFeel')) << 5) |
        (bit(target.flag('beep')) << 6),
    offHours,
    (mode << 4) | (bit(offHours > 0) << 2) | fan,
    ((target.flag('power') ? 2 : 1) << 6) | swing,
    bit(target.flag('sleep')) << 3,
    0,
  ];
  bytes.add(byteSum(bytes.expand((byte) => [byte & 0xf, byte >> 4])));
  final writer = PulseWriter();
  const FrameTiming(
    8500,
    4200,
    500,
    1600,
    500,
    550,
    500,
    100000,
  ).writeBytes(writer, bytes);
  return writer.finish();
}
