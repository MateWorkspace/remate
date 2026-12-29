import '../utils/pulse_writer.dart';
import '../utils/state_input.dart';
import '../utils/frame.dart';
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

// IRremoteESP8266 ir_Carrier.cpp and ir_Carrier.h.
const supportedStates = <String>{
  'power',
  'temperature',
  'mode',
  'fanSpeed',
  'verticalSwing',
  'sleep',
  'onTimer',
  'offTimer',
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  final data = <int>[0x84, 0x55, 0x2A, 0x2C, 0, 0, 0x90, 0x10];
  field(data, 2, 4, 2, target.choice('mode', {'heat': 1, 'cool': 2, 'fan': 3}));
  field(
    data,
    2,
    6,
    2,
    target.choice('fanSpeed', {'auto': 0, 'low': 1, 'medium': 2, 'high': 3}),
  );
  field(data, 3, 0, 4, target.units('temperature', 16, 30) - 16);
  field(data, 3, 5, 1, target.flagBit('verticalSwing'));
  field(data, 4, 4, 1, target.flagBit('power'));
  final onTimer = target.units('onTimer', 0, 540, step: 60) ~/ 60;
  final offTimer = target.units('offTimer', 0, 540, step: 60) ~/ 60;
  final sleep = target.flagBit('sleep');
  if ((onTimer > 0 ? 1 : 0) + (offTimer > 0 ? 1 : 0) + sleep > 1) {
    throw ArgumentError(
      'Carrier AC64 permits one active timer or sleep setting',
    );
  }
  if (onTimer > 0) {
    field(data, 4, 6, 1, 1);
    field(data, 6, 4, 4, onTimer);
  }
  if (offTimer > 0 || sleep == 1) {
    field(data, 4, 5, 1, sleep == 1 ? 0 : 1);
    field(data, 7, 4, 4, sleep == 1 ? 2 : offTimer);
  }
  field(data, 4, 7, 1, sleep);
  var checksum = data[2] >> 4;
  for (final byte in data.skip(3)) {
    checksum += (byte >> 4) + (byte & 0xF);
  }
  field(data, 2, 0, 4, checksum);
  final writer = PulseWriter();
  appendFrame(
    writer,
    data,
    headerMark: 8940,
    headerSpace: 4556,
    bitMark: 503,
    oneSpace: 1736,
    zeroSpace: 615,
  );
  return writer.finish();
}
