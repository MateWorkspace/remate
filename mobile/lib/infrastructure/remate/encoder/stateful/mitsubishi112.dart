import '../utils/pulse_writer.dart';
import '../utils/state_input.dart';
import '../utils/frame.dart';
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

// IRremoteESP8266 ir_Mitsubishi.cpp and ir_Mitsubishi.h.
const supportedStates = <String>{
  'power',
  'temperature',
  'mode',
  'fanSpeed',
  'verticalSwing',
  'horizontalSwing',
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  final data = <int>[
    0x23,
    0xCB,
    0x26,
    0x01,
    0,
    0x24,
    3,
    0x0B,
    0x10,
    0,
    0,
    0,
    0x30,
    0,
  ];
  field(data, 5, 2, 1, target.flagBit('power'));
  field(
    data,
    6,
    0,
    3,
    target.choice('mode', {'cool': 3, 'dry': 2, 'heat': 1, 'auto': 7}),
  );
  field(data, 7, 0, 4, 31 - target.units('temperature', 16, 31));
  field(
    data,
    8,
    0,
    3,
    target.choice('fanSpeed', {'quiet': 2, 'low': 3, 'medium': 5, 'high': 0}),
  );
  field(
    data,
    8,
    3,
    3,
    target.choice('verticalSwing', {
      'highest': 1,
      'high': 2,
      'middle': 3,
      'low': 4,
      'lowest': 5,
      'auto': 7,
    }),
  );
  field(
    data,
    12,
    2,
    4,
    target.choice('horizontalSwing', {
      'leftmost': 1,
      'left': 2,
      'middle': 3,
      'right': 4,
      'rightmost': 5,
      'wide': 8,
      'auto': 12,
    }),
  );
  data[13] = byteSum(data.take(13));
  final writer = PulseWriter();
  appendFrame(
    writer,
    data,
    headerMark: 3450,
    headerSpace: 1696,
    bitMark: 450,
    oneSpace: 1250,
    zeroSpace: 385,
  );
  return writer.finish();
}
