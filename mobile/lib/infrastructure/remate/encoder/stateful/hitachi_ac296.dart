import '../utils/pulse_writer.dart';
import '../utils/state_input.dart';
import '../utils/frame.dart';
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

// IRremoteESP8266 ir_Hitachi.cpp and ir_Hitachi.h.
const supportedStates = <String>{'power', 'temperature', 'mode', 'fanSpeed'};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  final data = List<int>.filled(37, 0);
  data[0] = 1;
  data[1] = 0x10;
  data[3] = 0x40;
  data[5] = 0xFF;
  data[7] = 0xCC;
  data[9] = 0x92;
  data[11] = 0x43;
  data[27] = 0xF1;
  data[35] = 3;
  final mode = target.choice('mode', {
    'cool': 3,
    'dry cool': 4,
    'heat': 6,
    'auto': 7,
    'auto dehumidifying': 9,
    'quick laundry': 10,
  });
  final temp = target.units('temperature', 16, 31);
  final fan = target.choice('fanSpeed', {
    'silent': 1,
    'low': 2,
    'medium': 3,
    'high': 4,
    'auto': 5,
  });
  field(data, 13, 2, 5, mode == 7 ? 1 : temp);
  data[25] = mode | (fan << 4);
  field(data, 27, 4, 1, target.flagBit('power'));
  invertBytePairs(data, 3);
  final writer = PulseWriter();
  appendFrame(
    writer,
    data,
    headerMark: 3300,
    headerSpace: 1700,
    bitMark: 400,
    oneSpace: 1250,
    zeroSpace: 500,
  );
  return writer.finish();
}
