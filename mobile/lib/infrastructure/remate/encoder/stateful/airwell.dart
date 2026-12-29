import '../utils/frame.dart';
import '../utils/pulse_writer.dart';
import '../utils/state_input.dart';
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

const supportedStates = <String>{
  'mode',
  'fanSpeed',
  'temperature',
  'power',
  'powerToggle',
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  final requestedPower = target['power'];
  final previousPower = previous?['power'];
  final requestedToggle = target.flag('powerToggle');
  if (requestedPower is bool && previousPower is! bool) {
    throw ArgumentError(
      'AIRWELL needs previous power for an absolute request.',
    );
  }
  if (requestedPower is bool && requestedToggle) {
    throw ArgumentError('AIRWELL power and powerToggle cannot be combined.');
  }
  final toggle = requestedPower is bool
      ? requestedPower != previousPower
      : requestedToggle;
  final mode = target.choice('mode', const {
    'cool': 1,
    'heat': 2,
    'auto': 3,
    'dry': 4,
    'fan': 5,
  });
  final fan = mode == 4
      ? 0
      : target.choice('fanSpeed', const {
          'low': 0,
          'medium': 1,
          'high': 2,
          'auto': 3,
        });
  var word = 0x140500002;
  word = withBits(word, 19, 4, target.whole('temperature') - 15);
  word = withBits(word, 28, 2, fan);
  word = withBits(word, 30, 3, mode);
  word = withBits(word, 33, 1, bit(toggle));

  final writer = PulseWriter();
  for (var frame = 0; frame < 3; frame++) {
    writer
      ..mark(2850)
      ..space(2850);
    for (var shift = 33; shift >= 0; shift--) {
      if (((word >> shift) & 1) == 0) {
        writer
          ..mark(950)
          ..space(950);
      } else {
        writer
          ..space(950)
          ..mark(950);
      }
    }
  }
  writer
    ..mark(3800)
    ..space(100000);
  return writer.finish();
}
