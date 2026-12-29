import '../utils/pulse_writer.dart';
import 'daikin.dart';
import 'daikin64.dart' show daikinBcdLeader, daikinBcdState;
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
  'powerful',
  'econo',
  'lightToggle',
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
    'auto': 10,
  });
  var fan = fields.option('fanSpeed', const {
    'auto': 1,
    'high': 2,
    'medium': 4,
    'low': 8,
    'quiet': 9,
    'powerful': 3,
  });
  final quiet = fields.flag('quiet') != 0;
  final powerful = fields.flag('powerful') != 0;
  final econo = fields.flag('econo', 4);
  if ((quiet && (powerful || fan == 3)) || (powerful && fan == 9)) {
    throw ArgumentError('DAIKIN128 quiet conflicts with powerful');
  }
  if ((quiet || powerful || econo != 0) && mode != 2 && mode != 8) {
    throw ArgumentError(
      'DAIKIN128 quiet, powerful and econo require cool or heat mode',
    );
  }
  if (quiet || powerful) fan = quiet ? 9 : 3;
  if (mode == 10 && (fan == 9 || fan == 3)) fan = 1;

  final first = daikinBcdState(fields, mode, fan);
  first[7] |= (daikinNibbleSum(first) & 0xf) << 4;
  final light = fields.option('lightToggle', const {
    'off': 0,
    'ceiling': 1,
    'wall': 8,
  });
  final second = [0xa1, light | econo, 0, 0, 0, 0, 0];
  second.add(daikinNibbleSum(second));

  final writer = PulseWriter();
  daikinBcdLeader(writer);
  const DaikinTiming(4600, 2500, 350, 954, 382, 20300).section(writer, first);
  const DaikinTiming(
    0,
    0,
    350,
    954,
    382,
    20300,
  ).section(writer, second, footerMark: 4600);
  return writer.finish();
}
