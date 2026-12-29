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
  'econo',
  'wifi',
  'light',
  'sleep',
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
    'fan': 1,
    'heat': 2,
    'dry': 4,
    'cool': 8,
  });
  final requestedFan = target.choice('fanSpeed', const {
    'high': 1,
    'medium': 2,
    'low': 4,
    'auto': 7,
  });
  final fan = switch (mode) {
    4 => 4,
    1 when requestedFan == 7 => 1,
    _ => requestedFan,
  };
  final cool = mode == 8;
  final onTimer = target.whole('onTimer');
  final offTimer = target.whole('offTimer');
  final onHours = onTimer ~/ 60 + 1;
  final offHours = offTimer ~/ 60 + 1;
  final bytes = [
    0x33,
    (fan << 5) | mode,
    (bit(target.flag('power')) << 7) |
        (bit(cool && target.flag('sleep')) << 6) |
        (bit(cool && target.flag('turbo')) << 5) |
        (bit(target.flag('wifi')) << 3) |
        (target.flag('verticalSwing') ? 7 : 0),
    ((mode == 4 ? 24 : target.whole('temperature')) - 16) |
        0x10 |
        (bit(cool && target.flag('econo')) << 6),
    (onTimer % 60) | ((onHours ~/ 12 & 1) << 7),
    (offTimer % 60) | ((offHours ~/ 12 & 1) << 7),
    0x3b,
    (onHours % 12) | ((offHours % 12) << 4),
    (bit(target.flag('light')) << 5) |
        (bit(offTimer > 0) << 6) |
        (bit(onTimer > 0) << 7),
  ];
  bytes.add(byteSum(bytes) ^ 0xff);
  final writer = PulseWriter();
  const FrameTiming(
    0,
    0,
    1026,
    2553,
    1026,
    554,
    1026,
    100000,
  ).writeBytes(writer, bytes, lsbFirst: false);
  return writer.finish();
}
