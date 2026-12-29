import '../utils/pulse_writer.dart';
import '../utils/state_input.dart';
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

const supportedStates = <String>{
  'power',
  'temperature',
  'mode',
  'fanSpeed',
  'swing',
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  if (!target.flag('power')) return _send(0xef7954);
  final swing = target['swing'];
  if (swing is! bool) throw ArgumentError.value(swing, 'swing');
  final previousSwing = previous?['swing'];
  if (previousSwing == null) {
    if (swing) {
      throw ArgumentError(
        'TRANSCOLD requires previousState.swing to resolve swing changes.',
      );
    }
  } else if (previousSwing is! bool) {
    throw ArgumentError.value(previousSwing, 'swing');
  } else if (swing != previousSwing) {
    return _send(0xe76154);
  }
  final mode = target.choice('mode', const {
    'cool': 6,
    'dry': 12,
    'auto': 14,
    'heat': 10,
    'fan': 2,
  });
  final fan = target.choice('fanSpeed', {
    'auto': mode == 12 || mode == 14 ? 6 : 15,
    'low': 9,
    'medium': 13,
    'high': 11,
  });
  final encodedTemp = (target.whole('temperature') - 17) ^ 15;
  var temperature = 0;
  for (var shift = 0; shift < 4; shift++) {
    temperature = (temperature << 1) | ((encodedTemp >> shift) & 1);
  }
  final state =
      (0xe0 | fan) << 16 |
      (mode == 2 ? 0xcf : (mode << 4) | temperature) << 8 |
      0x54;
  return _send(state);
}

List<int> _send(int value) {
  final writer = PulseWriter()
    ..mark(5944)
    ..space(7563);
  for (final shift in const [16, 8, 0]) {
    final byte = (value >> shift) & 255;
    writer.bits(
      (byte << 8) | (byte ^ 255),
      16,
      oneMark: 555,
      oneSpace: 3556,
      zeroMark: 555,
      zeroSpace: 1526,
    );
  }
  writer
    ..mark(555)
    ..space(7563)
    ..mark(555)
    ..space(100000);
  return writer.finish();
}
