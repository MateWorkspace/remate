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
  'quiet',
  'xFan',
  'ion',
  'light',
  'horizontalSwing',
  'verticalSwing',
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
    'fan': 3,
    'heat': 4,
  });
  final fan = target.choice('fanSpeed', const {
    'auto': 0,
    '1': 1,
    '2': 2,
    '3': 3,
    '4': 4,
    '5': 5,
  });
  final swing = target.choice('verticalSwing', const {
    'off': 0,
    'auto': 1,
    'highest': 2,
    'high': 3,
    'middle': 4,
    'low': 5,
    'lowest': 6,
    'lower sweep': 7,
    'middle sweep': 9,
    'upper sweep': 11,
  });
  final horizontal = target.flag('horizontalSwing');
  final settings = [
    mode |
        (bit(target.flag('power')) << 3) |
        (fan.clamp(0, 3) << 4) |
        (bit(horizontal || (swing & 1) == 1) << 6),
    (mode == 0 || mode == 2 ? 25 : target.whole('temperature')) - 16,
    (bit(target.flag('turbo')) << 4) |
        (bit(target.flag('light')) << 5) |
        (bit(target.flag('ion')) << 6) |
        (bit((mode == 1 || mode == 2) && target.flag('xFan')) << 7),
  ];
  final writer = PulseWriter();
  const command = FrameTiming(9010, 4505, 680, 1530, 680, 510, 0, 0);
  const marker = FrameTiming(0, 0, 680, 1530, 680, 510, 680, 19975);
  const detail = FrameTiming(0, 0, 680, 1530, 680, 510, 680, 39950);
  final frames = [
    [...settings, 0x50, swing | (bit(horizontal) << 4), 0, 0],
    [...settings, 0x70, bit(target.flag('quiet')) << 7, 0, fan << 4],
  ];
  for (final frame in frames) {
    final checksum =
        (10 +
            byteSum(frame.take(4).map((byte) => byte & 0xf)) +
            byteSum(frame.skip(4).map((byte) => byte >> 4))) &
        0xf;
    command.writeBytes(writer, frame.take(4));
    marker.writeWord(writer, 2, 3);
    detail.writeBytes(writer, [...frame.skip(4), checksum << 4]);
  }
  return writer.finish();
}
