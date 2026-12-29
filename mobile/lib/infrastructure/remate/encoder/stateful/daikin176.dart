import '../utils/pulse_writer.dart';
import 'daikin.dart';
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

const supportedStates = <String>{...daikinCore, 'horizontalSwing', 'remoteId'};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  final fields = DaikinFields(target);
  final mode = fields.option('mode', const {
    'fan': 0,
    'heat': 1,
    'cool': 2,
    'auto': 3,
    'dry': 7,
  });
  final alternate = mode == 7
      ? 2
      : mode == 0
      ? 6
      : 7;
  final temperature = mode == 7 || mode == 0
      ? 17
      : fields.number('temperature', 10, 32);
  final fan = fields.option('fanSpeed', const {'minimum': 1, 'maximum': 3});
  final swing = fields.option('horizontalSwing', const {'auto': 5, 'off': 6});
  final id = 0x18 | fields.number('remoteId', 0, 1);
  final state = [
    0x11,
    0xda,
    0x17,
    id,
    4,
    0,
    0,
    0x11,
    0xda,
    0x17,
    id,
    0,
    (alternate << 4) | 3,
    0,
    (mode << 4) | fields.flag('power'),
    0,
    0,
    (temperature - 9) << 1,
    (fan << 4) | swing,
    0,
    0x20,
    0,
  ];
  final writer = PulseWriter();
  const DaikinTiming(
    5070,
    2140,
    370,
    1780,
    710,
    29410,
  ).send(writer, state, [7, 15]);
  return writer.finish();
}
