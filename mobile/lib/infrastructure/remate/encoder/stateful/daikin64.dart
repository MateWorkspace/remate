import '../utils/pulse_writer.dart';
import 'daikin.dart';
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

const supportedStates = <String>{
  'powerToggle',
  'mode',
  'temperature',
  'fanSpeed',
  'verticalSwing',
  'sleep',
  'quiet',
  'turbo',
  'clock',
  'onTimer',
  'offTimer',
  'onTimerEnabled',
  'offTimerEnabled',
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  final fields = DaikinFields(target);
  final mode = fields.option('mode', const {
    'dry': 1,
    'cool': 2,
    'fan': 4,
    'heat': 8,
  });
  final fan = fields.option('fanSpeed', daikinBcdFans);
  final quiet = fields.flag('quiet') != 0;
  final turbo = fields.flag('turbo') != 0;
  if ((quiet && (turbo || fan == 3)) || (turbo && fan == 9)) {
    throw ArgumentError('DAIKIN64 quiet conflicts with turbo');
  }
  final state = daikinBcdState(
    fields,
    mode,
    quiet
        ? 9
        : turbo
        ? 3
        : fan,
  );
  state[7] |= (daikinNibbleSum(state) & 0xf) << 4;

  final writer = PulseWriter();
  daikinBcdLeader(writer);
  const DaikinTiming(4600, 2500, 350, 954, 382, 20300).section(writer, state);
  writer
    ..mark(4600)
    ..space(100000);
  return writer.finish();
}

const daikinBcdFans = {
  'auto': 1,
  'high': 2,
  'medium': 4,
  'low': 8,
  'quiet': 9,
  'turbo': 3,
};

// Shared first-section layout of the 64- and 128-bit variants.
List<int> daikinBcdState(DaikinFields fields, int mode, int fan) {
  final clock = fields.number('clock', 0, 1439);
  final on = fields.number('onTimer', 0, 1410, 30);
  final off = fields.number('offTimer', 0, 1410, 30);
  return [
    0x16,
    mode | (fan << 4),
    daikinBcd(clock % 60),
    daikinBcd(clock ~/ 60),
    daikinBcd(on ~/ 60) |
        (on % 60 == 30 ? 0x40 : 0) |
        fields.flag('onTimerEnabled', 0x80),
    daikinBcd(off ~/ 60) |
        (off % 60 == 30 ? 0x40 : 0) |
        fields.flag('offTimerEnabled', 0x80),
    daikinBcd(fields.number('temperature', 16, 30)),
    4 |
        fields.flag('powerToggle', 8) |
        fields.flag('sleep', 2) |
        fields.flag('verticalSwing'),
  ];
}

void daikinBcdLeader(PulseWriter writer) {
  for (var copy = 0; copy < 2; copy++) {
    writer
      ..mark(9800)
      ..space(9800);
  }
}
