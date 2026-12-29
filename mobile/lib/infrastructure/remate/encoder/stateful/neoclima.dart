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
  'sleep',
  'turbo',
  'econo',
  'light',
  'ion',
  'freshAir',
  'hold',
  'eye',
  'heat8C',
  'verticalSwing',
  'horizontalSwing',
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  final mode = (target['mode'] == null)
      ? 1
      : target.choice('mode', const {
          'auto': 0,
          'cool': 1,
          'dry': 2,
          'fan': 3,
          'heat': 4,
        });
  final fan = (mode == 2 || target['fanSpeed'] == null)
      ? 3
      : target.choice('fanSpeed', const {
          'auto': 0,
          'high': 1,
          'medium': 2,
          'low': 3,
        });
  final fahrenheit = target['temperatureUnit'] == 'Fahrenheit';
  final celsius = (target['temperature'] as num?)?.toInt() ?? 26;
  final temperature = fahrenheit
      ? (celsius * 1.8 + 32).round().clamp(61, 90) - 61
      : celsius - 16;
  final commands = <int>[];
  for (final entry in _buttons.entries) {
    if (target[entry.key] != null &&
        target[entry.key] != previous?[entry.key]) {
      commands.add(entry.value);
    }
  }
  if (target['temperature'] != null &&
      target['temperature'] != previous?['temperature']) {
    final last = previous?['temperature'] as num? ?? 26;
    commands.add(celsius < last ? 3 : 2);
  }
  if (commands.isEmpty) commands.add(0);

  final writer = PulseWriter();
  const timing = FrameTiming(6112, 7391, 537, 1651, 537, 571, 537, 7391);
  for (final command in commands) {
    final bytes = [
      0,
      (bit(target['heat8C'] == true) << 1) | (bit(target['ion'] == true) << 2),
      0,
      bit(target['light'] == true) |
          (bit(target['hold'] == true) << 2) |
          (bit(target['turbo'] == true) << 3) |
          (bit(target['econo'] == true) << 4) |
          (bit(target['eye'] == true) << 6),
      0,
      command | (bit(target['freshAir'] == true) << 7),
      0,
      bit(target['sleep'] == true) |
          (bit(target['power'] != false) << 1) |
          ((target['verticalSwing'] == true ? 1 : 2) << 2) |
          (bit(target['horizontalSwing'] == false) << 4) |
          (fan << 5) |
          (bit(fahrenheit) << 7),
      0,
      (mode << 5) | temperature,
      0xa5,
    ];
    bytes.add(byteSum(bytes));
    timing.writeBytes(writer, bytes);
    writer
      ..mark(537)
      ..space(100000);
  }
  return writer.finish();
}

const _buttons = <String, int>{
  'power': 0,
  'mode': 1,
  'verticalSwing': 4,
  'fanSpeed': 5,
  'horizontalSwing': 7,
  'hold': 8,
  'sleep': 9,
  'turbo': 10,
  'light': 11,
  'econo': 13,
  'eye': 14,
  'ion': 20,
  'freshAir': 21,
  'heat8C': 29,
  'temperatureUnit': 30,
};
