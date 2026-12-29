import '../utils/pulse_writer.dart';
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

const supportedStates = <String>{
  'powerToggle',
  'mode',
  'temperature',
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
  final powerToggle = target['powerToggle'];
  if (powerToggle is! bool) {
    throw ArgumentError.value(powerToggle, 'powerToggle');
  }
  final horizontal = target['horizontalSwing'];
  if (horizontal is! bool) {
    throw ArgumentError.value(horizontal, 'horizontalSwing');
  }
  final temperature = target['temperature'];
  if (temperature is! int || temperature < 16 || temperature > 30) {
    throw ArgumentError.value(temperature, 'temperature', 'Expected 16–30 °C');
  }

  final mode = const {
    'fan': 1,
    'cool': 2,
    'dry': 3,
    'heat': 4,
    'auto': 6,
  }[target['mode']];
  final fan = const {
    'minimum': 2,
    'low': 3,
    'medium': 4,
    'high': 5,
    'maximum': 6,
    'auto': 15,
  }[target['fanSpeed']];
  final vertical = const {
    'highest': 1,
    'high': 2,
    'middle': 3,
    'low': 4,
    'lowest': 5,
    'auto': 7,
  }[target['verticalSwing']];
  if (mode == null) throw ArgumentError.value(target['mode'], 'mode');
  if (fan == null) throw ArgumentError.value(target['fanSpeed'], 'fanSpeed');
  if (vertical == null) {
    throw ArgumentError.value(target['verticalSwing'], 'verticalSwing');
  }

  final high =
      ((mode | (powerToggle ? 0 : 8)) << 8) | (fan << 4) | (temperature - 15);
  final low = 0x3684 | (vertical << 4) | (horizontal ? 8 : 0);

  final writer = PulseWriter();
  _section(writer, high, blocks: 2);
  _section(writer, low, blocks: 2);
  return writer.finish();
}

// IRremoteESP8266 ir_Panasonic.cpp, sendPanasonicAC32.
void _section(PulseWriter writer, int half, {required int blocks}) {
  final low = half & 0xff;
  final high = half >> 8;
  for (var block = 0; block < blocks; block++) {
    writer
      ..mark(3543)
      ..space(3450);
    for (final byte in [low, low, high, high]) {
      writer.bits(
        byte,
        8,
        oneMark: 920,
        oneSpace: 2575,
        zeroMark: 920,
        zeroSpace: 828,
        lsbFirst: true,
      );
    }
  }
  writer
    ..mark(3543)
    ..space(3450)
    ..mark(920)
    ..space(13946);
}
