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
  'temperatureUnit',
  'onTimer',
  'offTimer',
  'onTimerEnabled',
  'offTimerEnabled',
  'turbo',
  'sleep',
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  final mode = target.choice('mode', const {
    'cool': 0,
    'dry': 1,
    'fan': 2,
    'auto': 4,
  });
  final fahrenheit =
      target.choice('temperatureUnit', const {'Celsius': 0, 'Fahrenheit': 1}) ==
      1;
  final celsius = target.whole('temperature');
  final temperature = fahrenheit
      ? (celsius * 1.8 + 32).round().clamp(64, 90) - 63
      : celsius - 17;
  var fan = target.choice('fanSpeed', const {
    'auto': 0,
    'high': 1,
    'medium': 2,
    'low': 3,
  });
  if (mode == 1 || mode == 4) fan = 0;
  if (mode == 2 && fan == 0) fan = 1;
  final onTimer = target.whole('onTimer');
  final offTimer = target.whole('offTimer');
  final bytes = [
    0x53,
    (switch (mode) {
          0 => temperature,
          2 => 6,
          _ => 0,
        }) |
        (fan << 5) |
        (bit(fahrenheit) << 7),
    bit(target.flag('power')) |
        (mode << 1) |
        (bit(target.flag('turbo')) << 4) |
        (bit(target.flag('sleep')) << 5),
    ((onTimer ~/ 60) << 1) | bit(target.flag('onTimerEnabled')),
    onTimer % 60,
    ((offTimer ~/ 60) << 1) | bit(target.flag('offTimerEnabled')),
    offTimer % 60,
  ];
  bytes.add(byteSum(bytes));
  final writer = PulseWriter();
  const FrameTiming(
    8984,
    4200,
    572,
    1558,
    572,
    510,
    572,
    100000,
  ).writeBytes(writer, bytes);
  return writer.finish();
}
