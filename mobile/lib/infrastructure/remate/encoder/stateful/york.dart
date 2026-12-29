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
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  final mode = target.choice('mode', const {
    'auto': 8,
    'cool': 2,
    'dry': 3,
    'fan': 4,
    'heat': 1,
  });
  final requestedFan = target.choice('fanSpeed', const {
    'low': 1,
    'medium': 2,
    'high': 3,
    'auto': 8,
  });
  final fan = switch (mode) {
    3 => 1,
    4 => requestedFan.clamp(1, 3),
    8 => 8,
    _ => requestedFan,
  };
  final temperature = target.whole('temperature');
  final lastTemperature = previous?['temperature'] as num? ?? 24;
  final power = target.flag('power');
  final key = previous == null
      ? (power ? 3 : 1)
      : (previous['power'] != power
            ? 1
            : (temperature > lastTemperature ? 2 : 3));
  final bytes = [
    0x08,
    0x10,
    0x07,
    0x02,
    0x40,
    0x08,
    key,
    fan | (bit(power) << 4),
    mode,
    temperature << 2,
    0,
    0,
    0,
    bit(target.flag('verticalSwing')),
  ];
  var crc = 0;
  for (final byte in bytes) {
    crc ^= byte;
    for (var bit = 0; bit < 8; bit++) {
      crc = (crc >> 1) ^ ((crc & 1) != 0 ? 0xa001 : 0);
    }
  }
  bytes.addAll([0xec, crc & 0xff, crc >> 8]);
  final writer = PulseWriter();
  const FrameTiming(
    4887,
    2267,
    612,
    1778,
    612,
    579,
    612,
    100000,
  ).writeBytes(writer, bytes);
  return writer.finish();
}
