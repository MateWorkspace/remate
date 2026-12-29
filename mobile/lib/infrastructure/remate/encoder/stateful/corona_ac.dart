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
  'econo',
  'onTimer',
  'offTimer',
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  final onTimer = target.whole('onTimer');
  final offTimer = target.whole('offTimer');
  if (onTimer > 0 && offTimer > 0) {
    throw ArgumentError('CORONA_AC can activate only one timer at a time.');
  }
  final timerActive = onTimer > 0 || offTimer > 0;
  final power = timerActive || target.flag('power');
  final powerButton = !timerActive && previous?['power'] != power;
  final fan = target.choice('fanSpeed', const {
    'auto': 0,
    'low': 1,
    'medium': 2,
    'high': 3,
  });
  final mode = target.choice('mode', const {
    'heat': 0,
    'dry': 1,
    'cool': 2,
    'fan': 3,
  });
  final settings0 = 0x10 | fan | (bit(target.flag('econo')) << 3);
  final settings1 =
      (target.whole('temperature') - 16) |
      (bit(power) << 4) |
      (bit(powerButton) << 5) |
      (mode << 6);
  final writer = PulseWriter();
  _section(writer, 0x3d, settings0, settings1);
  _timer(writer, 0x6d, onTimer);
  _timer(writer, 0xcd, offTimer);
  return writer.finish();
}

void _timer(PulseWriter writer, int label, int minutes) {
  final ticks = minutes == 0 ? 0xffff : minutes * 30;
  _section(writer, label, ticks & 255, ticks >> 8);
}

void _section(PulseWriter writer, int label, int data0, int data1) {
  const FrameTiming(3500, 1680, 450, 1270, 450, 420, 450, 10800).writeBytes(
    writer,
    [0x28, 0x61, label, data0, data0 ^ 255, data1, data1 ^ 255],
  );
}
