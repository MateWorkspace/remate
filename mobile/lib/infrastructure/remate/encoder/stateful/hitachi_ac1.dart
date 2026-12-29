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
  'swingToggle',
  'powerToggle',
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
  final data = <int>[
    0xB2,
    0xAE,
    0x4D,
    0x91,
    0xF0,
    0xE1,
    0xA4,
    0,
    0,
    0,
    0,
    0x61,
    0x24,
  ];
  final mode = target.choice('mode', {
    'dry': 2,
    'fan': 4,
    'cool': 6,
    'heat': 9,
    'auto': 14,
  });
  final temperature = target.units('temperature', 16, 32);
  var fan = target.choice('fanSpeed', {
    'auto': 1,
    'low': 8,
    'medium': 4,
    'high': 2,
  });
  final sleep = target.units('sleep', 0, 4);
  final offTimer = reverseBits(target.units('offTimer', 0, 65535), 16);
  final onTimer = reverseBits(target.units('onTimer', 0, 65535), 16);
  if (mode == 2 || (mode == 4 || mode == 9) && fan == 1) fan = 8;
  if (mode == 14) fan = 1;
  data[5] = (mode << 4) | fan;
  field(data, 6, 2, 5, reverseBits((mode == 14 ? 25 : temperature) - 7, 5));
  data[7] = offTimer >> 8;
  data[8] = offTimer & 0xFF;
  data[9] = onTimer >> 8;
  data[10] = onTimer & 0xFF;
  field(data, 11, 0, 1, target.flagBit('swingToggle'));
  field(data, 11, 1, 3, mode == 14 || mode == 6 ? sleep : 0);
  field(data, 11, 4, 1, target.flagBit('powerToggle'));
  field(data, 11, 5, 1, target.flagBit('power'));
  field(data, 11, 6, 1, target.flagBit('verticalSwing'));
  field(data, 11, 7, 1, target.flagBit('horizontalSwing'));
  var checksum = 0;
  for (final byte in data.skip(5).take(7)) {
    checksum += reverseBits(byte & 0xF, 4) + reverseBits(byte >> 4, 4);
  }
  data[12] = reverseBits(checksum, 8);
  final writer = PulseWriter();
  appendFrame(
    writer,
    data,
    headerMark: 3400,
    headerSpace: 3400,
    bitMark: 400,
    oneSpace: 1250,
    zeroSpace: 500,
    lsbFirst: false,
  );
  return writer.finish();
}
