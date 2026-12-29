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
    0x21,
    0,
    0x40,
    0xC2,
    0xC7,
    4,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
  ];
  field(data, 5, 6, 1, target.flagBit('power'));
  field(
    data,
    6,
    0,
    3,
    target.choice('mode', {
      'fan': 0,
      'cool': 1,
      'heat': 2,
      'auto': 3,
      'dry': 5,
    }),
  );
  field(data, 6, 4, 4, target.units('temperature', 17, 30) - 16);
  field(
    data,
    7,
    1,
    2,
    target.choice('fanSpeed', {'quiet': 0, 'low': 1, 'medium': 2, 'high': 3}),
  );
  field(
    data,
    7,
    4,
    4,
    target.choice('verticalSwing', {
      'lowest': 0,
      'low': 1,
      'high': 2,
      'highest': 3,
      'auto': 12,
    }),
  );
  for (var i = 5; i < 11; i++) {
    data[i + 6] = data[i] ^ 0xFF;
  }
  final writer = PulseWriter();
  appendFrame(
    writer,
    data,
    headerMark: 3324,
    headerSpace: 1474,
    bitMark: 467,
    oneSpace: 1137,
    zeroSpace: 351,
  );
  return writer.finish();
}
