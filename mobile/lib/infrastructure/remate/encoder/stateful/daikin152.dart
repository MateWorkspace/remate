import '../utils/pulse_writer.dart';
import 'daikin.dart';
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

const supportedStates = <String>{
  ...daikinCore,
  'verticalSwing',
  'powerful',
  'quiet',
  'comfort',
  'econo',
  'sensor',
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  final fields = DaikinFields(target);
  final mode = fields.mode;
  final powerful = fields.flag('powerful');
  final quiet = fields.flag('quiet', 0x20);
  final comfort = fields.flag('comfort', 2);
  final econo = fields.flag('econo', 4);
  if (powerful != 0 && (quiet != 0 || comfort != 0 || econo != 0)) {
    throw ArgumentError(
      'DAIKIN152 powerful conflicts with quiet, comfort and econo',
    );
  }
  final fan = comfort == 0 ? fields.fan : 10;
  final swing = comfort == 0 ? fields.flag('verticalSwing', 15) : 0;
  final temperature = switch (mode) {
    6 => 96,
    2 => 18,
    _ => fields.number('temperature', mode == 4 ? 10 : 18, 32),
  };
  final state = [
    0x11,
    0xda,
    0x27,
    0,
    0,
    (mode << 4) | fields.flag('power'),
    temperature << 1,
    0,
    (fan << 4) | swing,
    0,
    0,
    0,
    0,
    powerful | quiet,
    0,
    0xc5,
    comfort | econo | fields.flag('sensor', 8),
    0,
    0,
  ];
  final writer = PulseWriter();
  const timing = DaikinTiming(3492, 1718, 433, 1529, 433, 25182);
  timing.preamble(writer);
  timing.send(writer, state, [19]);
  return writer.finish();
}
