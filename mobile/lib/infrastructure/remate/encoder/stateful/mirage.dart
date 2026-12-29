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
  'turbo',
  'sleep',
  'light',
  'verticalSwing',
  'clock',
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  // KKG9AC1 uses the clock and directional swing fields from the seeded profile.
  if (target['mode'] == 'auto') {
    throw UnsupportedError(
      'Mirage KKG9AC1 has no documented Auto mode wire value.',
    );
  }
  final mode = target.choice('mode', const {
    'heat': 1,
    'cool': 2,
    'dry': 3,
    'fan': 5,
  });
  final fan = target.choice('fanSpeed', const {
    'auto': 0,
    'high': 1,
    'medium': 2,
    'low': 3,
  });
  final swing = target.choice('verticalSwing', const {
    'off': 0,
    'lowest': 3,
    'low': 5,
    'middle': 7,
    'high': 9,
    'highest': 11,
    'auto': 13,
  });
  final clock = target.whole('clock');
  final bytes = [
    0x56,
    target.whole('temperature') + 0x5c,
    0,
    bit(target.flag('light')) << 3,
    (mode << 4) | fan,
    (swing + (target.flag('power') ? 0 : 0x5f)) << 1,
    bit(target.flag('sleep')) << 7,
    bit(mode == 2 && target.flag('turbo')) << 3,
    0x0c,
    0,
    0x0c,
    0,
    _bcd(clock % 60),
    _bcd(clock ~/ 60),
  ];
  bytes.add(byteSum(bytes.expand((byte) => [byte & 0xf, byte >> 4])));
  final writer = PulseWriter();
  const FrameTiming(
    8360,
    4248,
    554,
    1592,
    554,
    545,
    554,
    100000,
  ).writeBytes(writer, bytes);
  return writer.finish();
}

int _bcd(int value) => ((value ~/ 10) << 4) | (value % 10);
