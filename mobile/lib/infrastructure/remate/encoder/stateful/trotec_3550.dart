import '../utils/frame.dart';
import '../utils/pulse_writer.dart';
import '../utils/state_input.dart';
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

const supportedStates = <String>{
  'power',
  'verticalSwing',
  'temperature',
  'temperatureUnit',
  'timer',
  'mode',
  'fanSpeed',
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  final celsiusDisplay = target['temperatureUnit'] == 'Celsius';
  final celsius = target.whole('temperature');
  final fahrenheit = celsiusDisplay
      ? (celsius * 1.8 + 32).floor()
      : (celsius * 1.8 + 32).round();
  final hours = target.whole('timer') ~/ 60;
  final mode = target.choice('mode', const {
    'auto': 0,
    'cool': 1,
    'dry': 2,
    'fan': 3,
  });
  final fan = target.choice('fanSpeed', const {
    'low': 1,
    'medium': 2,
    'high': 3,
  });
  final bytes = [
    0x55,
    ((celsius - 16) << 4) |
        (bit(hours > 0) << 3) |
        (bit(target.flag('power')) << 1) |
        bit(target.flag('verticalSwing')),
    hours,
    ((fahrenheit - 59).clamp(0, 27)) & 31,
    0,
    0,
    (fan << 4) | mode,
    celsiusDisplay ? 0x88 : 0x08,
  ];
  bytes.add(byteSum(bytes));
  final writer = PulseWriter();
  const FrameTiming(
    12000,
    5130,
    550,
    1950,
    550,
    500,
    550,
    100000,
  ).writeBytes(writer, bytes, lsbFirst: false);
  return writer.finish();
}
