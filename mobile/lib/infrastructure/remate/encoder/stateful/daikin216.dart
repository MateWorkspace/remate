import '../utils/pulse_writer.dart';
import 'daikin.dart';
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

const supportedStates = <String>{
  ...daikinCore,
  'verticalSwing',
  'horizontalSwing',
  'powerful',
  'quiet',
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  final fields = DaikinFields(target);
  final powerful = fields.flag('powerful');
  var fan = fields.fan;
  if (fields.flag('quiet') != 0) fan = 11;
  if (powerful != 0 && fan == 11) {
    throw ArgumentError('DAIKIN216 powerful conflicts with quiet');
  }
  final state = [
    0x11,
    0xda,
    0x27,
    0xf0,
    0,
    0,
    0,
    0,
    0x11,
    0xda,
    0x27,
    0,
    0,
    (fields.mode << 4) | fields.flag('power'),
    fields.number('temperature', 10, 32) << 1,
    0,
    (fan << 4) | fields.flag('verticalSwing', 15),
    fields.flag('horizontalSwing', 15),
    0,
    0,
    0,
    powerful,
    0,
    0xc0,
    0,
    0,
    0,
  ];
  final writer = PulseWriter();
  const DaikinTiming(
    3440,
    1750,
    420,
    1300,
    450,
    29650,
  ).send(writer, state, [8, 19]);
  return writer.finish();
}
