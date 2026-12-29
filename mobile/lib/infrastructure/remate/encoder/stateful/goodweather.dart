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
  'sleep',
  'turbo',
  'light',
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  final temperature = target.whole('temperature');
  final mode = target.choice('mode', const {
    'auto': 0,
    'cool': 1,
    'dry': 2,
    'fan': 3,
    'heat': 4,
  });
  final fan = target.choice('fanSpeed', const {
    'auto': 0,
    'high': 1,
    'medium': 2,
    'low': 3,
  });
  final swing = target.choice('verticalSwing', const {
    'fast': 0,
    'slow': 1,
    'off': 2,
  });
  final previousTemperature = previous?['temperature'] as num? ?? 16;
  final toggleCommands = <int>[
    if ((previous?['turbo'] ?? false) != target['turbo']) 0x0a,
    if ((previous?['light'] ?? false) != target['light']) 0x0b,
  ];
  final command = switch (previous) {
    null => 0,
    _ when previous['power'] != target['power'] => 0,
    _ when previous['mode'] != target['mode'] => 1,
    _ when previousTemperature != temperature =>
      temperature > previousTemperature ? 2 : 3,
    _ when previous['verticalSwing'] != target['verticalSwing'] => 4,
    _ when previous['fanSpeed'] != target['fanSpeed'] => 5,
    _ when previous['sleep'] != target['sleep'] => 9,
    _ when toggleCommands.isNotEmpty => toggleCommands.removeAt(0),
    _ => 0,
  };
  final writer = PulseWriter();
  for (final command in [command, ...toggleCommands]) {
    final bytes = [
      0,
      (bit(command == 0x0a && target.flag('turbo')) << 3) |
          bit(command == 0x0b && target.flag('light')),
      command,
      bit(target.flag('sleep')) |
          (bit(target.flag('power')) << 1) |
          (swing << 2) |
          (fan << 5),
      (temperature - 16) | (mode << 5),
      0xd5,
    ];
    const FrameTiming(6820, 6820, 580, 580, 580, 1860, 580, 6820).writeBytes(
      writer,
      [
        for (final byte in bytes) ...[byte, byte ^ 0xff],
      ],
    );
    writer
      ..mark(580)
      ..space(100000);
  }
  return writer.finish();
}
