import '../utils/pulse_writer.dart';
import '../utils/state_input.dart';
import '../utils/frame.dart';
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

// IRremoteESP8266 ir_Gree.cpp, ir_Gree.h and ir_Kelvinator.cpp.
const supportedStates = <String>{
  'power',
  'temperature',
  'mode',
  'fanSpeed',
  'verticalSwing',
  'horizontalSwing',
  'swingAuto',
  'turbo',
  'econo',
  'iFeel',
  'wifi',
  'xFan',
  'sleep',
  'light',
  'temperatureUnit',
  'timer',
  'displayTemperature',
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  final power = target.flagBit('power');
  final mode = target.choice('mode', {
    'auto': 0,
    'cool': 1,
    'dry': 2,
    'fan': 3,
    'heat': 4,
    'economy': 5,
  });
  if (mode == 5) {
    throw UnsupportedError(
      'GREE economy mode requires the YX1FSF remote profile',
    );
  }
  final fan = target.choice('fanSpeed', {
    'auto': 0,
    'low': 1,
    'medium': 2,
    'high': 3,
  });
  final vertical = target.choice('verticalSwing', {
    'last position': 0,
    'auto': 1,
    'up': 2,
    'middle up': 3,
    'middle': 4,
    'middle down': 5,
    'down': 6,
    'lower sweep': 7,
    'middle sweep': 9,
    'upper sweep': 11,
  });
  final autoSwing =
      target.flagBit('swingAuto') == 1 || vertical == 1 || vertical >= 7;
  final effectiveVertical =
      autoSwing && (vertical == 0 || vertical >= 2 && vertical <= 6)
      ? 1
      : vertical;
  final horizontal = target.choice('horizontalSwing', {
    'off': 0,
    'auto': 1,
    'leftmost': 2,
    'left': 3,
    'middle': 4,
    'right': 5,
    'rightmost': 6,
  });
  final fahrenheit = target.choice('temperatureUnit', {
    'Celsius': 0,
    'Fahrenheit': 1,
  });
  final temperature = fahrenheit == 1
      ? ((target.units('temperature', 61, 86) + 0.6 - 32) * 5 / 9).clamp(16, 30)
      : target.units('temperature', 16, 30);
  final celsius = mode == 0 ? 25 : temperature;
  final timer = target.units('timer', 0, 1440, step: 30);
  final hours = timer ~/ 60;
  final data = <int>[0, 9, 0x20, 0x50, 0, 0x20, 0, 0];
  field(data, 0, 0, 3, mode);
  field(data, 0, 3, 1, power);
  field(data, 0, 4, 2, mode == 2 ? 1 : fan);
  field(data, 0, 6, 1, autoSwing ? 1 : 0);
  field(data, 0, 7, 1, target.flagBit('sleep'));
  field(data, 1, 0, 4, celsius.toInt() - 16);
  field(data, 1, 4, 1, (timer % 60) ~/ 30);
  field(data, 1, 5, 2, hours ~/ 10);
  field(data, 1, 7, 1, timer > 0 ? 1 : 0);
  field(data, 2, 0, 4, hours % 10);
  field(data, 2, 4, 1, target.flagBit('turbo'));
  field(data, 2, 5, 1, target.flagBit('light'));
  field(data, 2, 6, 1, power); // Reference default model YAW1F.
  field(data, 2, 7, 1, target.flagBit('xFan'));
  field(data, 3, 2, 1, (celsius * 2).toInt() & 1);
  field(data, 3, 3, 1, fahrenheit);
  field(data, 4, 0, 4, effectiveVertical);
  field(data, 4, 4, 3, horizontal);
  field(
    data,
    5,
    0,
    2,
    target.choice('displayTemperature', {
      'Off': 0,
      'Set temperature': 1,
      'Indoor temperature': 2,
      'Outdoor temperature': 3,
    }),
  );
  field(data, 5, 2, 1, target.flagBit('iFeel'));
  field(data, 5, 6, 1, target.flagBit('wifi'));
  field(data, 7, 2, 1, target.flagBit('econo'));
  var checksum = 10;
  for (final byte in data.take(4)) {
    checksum += byte & 0xF;
  }
  for (final byte in data.skip(4).take(3)) {
    checksum += byte >> 4;
  }
  field(data, 7, 4, 4, checksum);
  final writer = PulseWriter();
  writer.mark(9000);
  writer.space(4500);
  for (final byte in data.take(4)) {
    writer.bits(
      byte,
      8,
      oneMark: 620,
      oneSpace: 1600,
      zeroMark: 620,
      zeroSpace: 540,
      lsbFirst: true,
    );
  }
  writer.bits(
    2,
    3,
    oneMark: 620,
    oneSpace: 1600,
    zeroMark: 620,
    zeroSpace: 540,
    lsbFirst: true,
  );
  writer.mark(620);
  writer.space(19980);
  appendFrame(
    writer,
    data.skip(4),
    headerMark: 0,
    headerSpace: 0,
    bitMark: 620,
    oneSpace: 1600,
    zeroSpace: 540,
    gap: 19980,
  );
  return writer.finish();
}
