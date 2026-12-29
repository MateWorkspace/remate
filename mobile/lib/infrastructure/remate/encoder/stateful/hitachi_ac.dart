import '../utils/pulse_writer.dart';
import '../utils/state_input.dart';
import '../utils/frame.dart';
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

// IRremoteESP8266 ir_Hitachi.cpp and ir_Hitachi.h.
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
  final data = List<int>.filled(28, 0);
  data.setAll(0, [0x80, 8, 0x0C, 2, 0xFD, 0x80, 0x7F, 0x88, 0x48, 0x10]);
  data[14] = 0x60;
  data[15] = 0x60;
  data[24] = 0x80;
  final mode = target.choice('mode', {
    'auto': 2,
    'heat': 3,
    'cool': 4,
    'dry': 5,
    'fan': 12,
  }, fallback: 0);
  final temperature = target.units('temperature', 16, 32);
  final fan = target.choice('fanSpeed', {
    'auto': 1,
    'low': 2,
    'medium': 3,
    '4': 4,
    'high': 5,
  }, fallback: mode == 0 ? 0 : 1);
  final temp = mode == 12 ? 64 : temperature;
  data[9] = temp == 16 ? 0x90 : 0x10;
  data[10] = reverseBits(mode, 8);
  data[11] = reverseBits(temp << 1, 8);
  data[13] = reverseBits(
    mode == 5
        ? fan.clamp(2, 3)
        : mode == 12
        ? fan.clamp(2, 5)
        : fan,
    8,
  );
  field(data, 14, 7, 1, target.flagBit('verticalSwing'));
  field(data, 15, 7, 1, target.flagBit('horizontalSwing'));
  field(data, 17, 0, 1, target.flagBit('power'));
  var checksum = 62;
  for (final byte in data.take(27)) {
    checksum -= reverseBits(byte, 8);
  }
  data[27] = reverseBits(checksum, 8);
  final writer = PulseWriter();
  appendFrame(
    writer,
    data,
    headerMark: 3300,
    headerSpace: 1700,
    bitMark: 400,
    oneSpace: 1250,
    zeroSpace: 500,
    lsbFirst: false,
  );
  return writer.finish();
}
