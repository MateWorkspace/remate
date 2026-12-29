import '../utils/pulse_writer.dart';
import 'daikin.dart';
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

const supportedStates = <String>{...daikinCore, 'verticalSwing'};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  final fields = DaikinFields(target);
  final swing = fields.option('verticalSwing', const {
    'lowest': 1,
    'low': 2,
    'middle': 3,
    'high': 4,
    'highest': 5,
    'auto': 15,
  });
  final state = [
    0x11,
    0xda,
    0x27,
    0xf0,
    0x0d,
    0,
    0,
    0x11,
    0xda,
    0x27,
    0,
    0xd3,
    (fields.mode << 4) | fields.flag('power'),
    (swing << 4) | 1,
    0,
    0,
    (fields.number('temperature', 10, 32) - 10) << 1,
    fields.fan,
    8,
    0,
  ];
  final writer = PulseWriter();
  const DaikinTiming(
    5000,
    2145,
    342,
    1786,
    700,
    29650,
  ).send(writer, state, [7, 13]);
  return writer.finish();
}
