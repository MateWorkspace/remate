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
  'sleep',
  'turbo',
  'ion',
  'swing',
  'clock',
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
    'auto': 0,
    'cool': 1,
    'dry': 2,
    'fan': 3,
    'heat': 4,
  });
  final fan = target.choice('fanSpeed', const {
    'auto': 1,
    'low': 5,
    'medium': 9,
    'high': 11,
    'auto cool': 12,
    'auto heat': 13,
  });
  final turbo = target.flag('turbo');
  final sleep = target.flag('sleep');
  if (turbo && sleep) {
    throw UnsupportedError('Vestel uses the same field for Turbo and Sleep.');
  }
  var command = 0x0f00d9001fef201;
  command = withBits(command, 20, 4, target.flag('swing') ? 10 : 15);
  command = withBits(command, 24, 4, turbo ? 7 : (sleep ? 3 : 1));
  command = withBits(
    command,
    36,
    4,
    target.whole('temperature').clamp(mode == 4 ? 16 : 18, 30) - 16,
  );
  command = withBits(command, 40, 4, fan);
  command = withBits(command, 44, 3, mode);
  command = withBits(command, 50, 1, bit(target.flag('ion')));
  command = withBits(command, 52, 2, target.flag('power') ? 3 : 0);

  final writer = PulseWriter();
  const timing = FrameTiming(3110, 9066, 520, 1535, 520, 480, 520, 100000);
  timing.writeWord(writer, _withChecksum(command), 56);
  const timerFields = ['clock', 'onTimer', 'offTimer'];
  if (timerFields.any((key) => target[key] != (previous?[key] ?? 0))) {
    final clock = target.whole('clock');
    final on = target.whole('onTimer');
    final off = target.whole('offTimer');
    final timer =
        0x201 |
        (((off ~/ 60) << 3 | off % 60 ~/ 10) << 20) |
        (((on ~/ 60) << 3 | on % 60 ~/ 10) << 28) |
        ((clock ~/ 60) << 36) |
        (bit(on > 0) << 41) |
        (bit(off > 0) << 42) |
        ((clock % 60) << 44);
    timing.writeWord(writer, _withChecksum(timer), 56);
  }
  return writer.finish();
}

int _withChecksum(int frame) {
  var sum = 2;
  for (var bit = 20; bit < 56; bit++) {
    sum += (frame >> bit) & 1;
  }
  return withBits(frame, 12, 8, 0xff - sum);
}
