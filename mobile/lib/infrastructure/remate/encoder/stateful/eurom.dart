import '../utils/frame.dart';
import '../utils/pulse_writer.dart';
import '../utils/state_input.dart';
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

const supportedStates = <String>{
  'mode',
  'temperature',
  'temperatureUnit',
  'power',
  'verticalSwing',
  'sleep',
  'onTimer',
  'offTimer',
  'fanSpeed',
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  final mode = target.choice('mode', const {
    'cool': 1,
    'dry': 0x72,
    'fan': 0x73,
    'heat': 4,
  });
  final celsius = target.whole('temperature');
  final supportsTemperature = mode == 1 || mode == 4;
  final modeTemperature = !supportsTemperature
      ? mode
      : celsius == 32
      ? mode | 8
      : ((celsius - 16) << 4) | mode;
  final fahrenheit =
      supportsTemperature && target['temperatureUnit'] == 'Fahrenheit'
      ? (celsius * 1.8 + 32).round().clamp(61, 90) + 4
      : 0;
  final offHours = target.whole('offTimer') ~/ 60;
  final onHours = target.whole('onTimer') ~/ 60;
  final bytes = [
    0x18,
    0x27,
    modeTemperature,
    (bit(target.flag('power')) << 7) | (bit(target.flag('verticalSwing')) << 6),
    fahrenheit,
    (bit(target.flag('sleep')) << 6) | _bcd(onHours),
    0,
    0x80 | _bcd(offHours),
    offHours > 0 ? 0x80 : 0,
    0x80,
    target.choice('fanSpeed', const {
      'low': 0x10,
      'medium': 0x20,
      'high': 0x40,
    }),
  ];
  bytes.add(
    bytes.skip(1).fold(-9, (sum, byte) => sum + (byte >> 4) + (byte & 15)) &
        255,
  );
  final writer = PulseWriter();
  const FrameTiming(
    3257,
    3187,
    454,
    1162,
    454,
    355,
    454,
    50058,
  ).writeBytes(writer, bytes, lsbFirst: false);
  return writer.finish();
}

int _bcd(int value) => ((value ~/ 10) << 4) | (value % 10);
