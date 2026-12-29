import '../utils/frame.dart';
import '../utils/pulse_writer.dart';
import '../utils/state_input.dart';
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

const supportedStates = <String>{
  'power',
  'powerToggle',
  'mode',
  'fanSpeed',
  'sleep',
  'temperature',
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  final requestedPower = target['power'];
  final previousPower = previous?['power'];
  final toggle = target.flag('powerToggle');
  if (requestedPower is bool && previousPower is! bool) {
    throw ArgumentError(
      'KELON needs previous power for an absolute power request.',
    );
  }
  if (requestedPower is bool && toggle) {
    throw ArgumentError('KELON power and powerToggle cannot be combined.');
  }
  final changePower = requestedPower is bool
      ? requestedPower != previousPower
      : toggle;
  final mode = target.choice('mode', const {
    'heat': 0,
    'auto': 1,
    'cool': 2,
    'dry': 3,
    'fan': 4,
  });
  final fan = target.choice('fanSpeed', const {
    'auto': 0,
    'low': 3,
    'medium': 2,
    'high': 1,
  });
  final bytes = [
    0x83,
    0x06,
    fan | (bit(changePower) << 2) | (bit(target.flag('sleep')) << 3),
    mode | ((target.whole('temperature') - 18) << 4),
    bit(mode == 1) << 7,
    0,
  ];
  final writer = PulseWriter();
  const FrameTiming(
    9000,
    4600,
    560,
    1680,
    560,
    600,
    560,
    200000,
  ).writeBytes(writer, bytes);
  return writer.finish();
}
