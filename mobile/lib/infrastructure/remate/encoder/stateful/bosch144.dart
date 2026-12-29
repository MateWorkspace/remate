import '../utils/pulse_writer.dart';
import '../utils/state_input.dart';
import '../utils/frame.dart';
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

// IRremoteESP8266 ir_Bosch.cpp and ir_Bosch.h.
const supportedStates = <String>{
  'power',
  'temperature',
  'mode',
  'fanSpeed',
  'quiet',
  'temperatureUnit',
};
const _off = <int>[
  0xB2,
  0x4D,
  0x7B,
  0x84,
  0xE0,
  0x1F,
  0xB2,
  0x4D,
  0x7B,
  0x84,
  0xE0,
  0x1F,
];
const _celsius = <int>[2, 0, 4, 12, 8, 24, 28, 20, 16, 48, 52, 36, 32, 40, 44];
const _fahrenheit = <int>[
  2,
  3,
  0,
  1,
  4,
  5,
  12,
  13,
  8,
  9,
  24,
  25,
  28,
  20,
  21,
  16,
  17,
  48,
  49,
  52,
  53,
  36,
  32,
  33,
  40,
  41,
  44,
];

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  final power = target.flagBit('power');
  final fahrenheit = target.choice('temperatureUnit', {
    'Celsius': 0,
    'Fahrenheit': 1,
  });
  final temp = fahrenheit == 1
      ? _fahrenheit[target.units('temperature', 60, 86) - 60]
      : _celsius[target.units('temperature', 16, 30) - 16];
  final mode = target.choice('mode', {
    'cool': 0,
    'dry': 3,
    'auto': 5,
    'heat': 6,
    'fan': 2,
  });
  final quiet = target.flagBit('quiet');
  final requestedFan = target.choice('fanSpeed', {
    'auto': 0x173,
    '20%': 0x1CA,
    '40%': 0x114,
    '60%': 0x09E,
    '80%': 0x068,
    '100%': 0x072,
  }, fallback: 50);
  if (power == 0) return _emit(_off);
  var fan = requestedFan;
  if ((mode == 3 || mode == 5) && target['fanSpeed'] != null) fan = 0x33;
  if (quiet == 1) fan = 0x173;
  final data = <int>[
    0xB2,
    0x4D,
    0x1F,
    0xE0,
    0xC8,
    0x37,
    0xB2,
    0x4D,
    0x1F,
    0xE0,
    0xC8,
    0x37,
    0xD5,
    0x65,
    0,
    0,
    0,
    0,
  ];
  for (final offset in [0, 6]) {
    field(data, offset + 2, 5, 3, fan >> 6);
    field(data, offset + 4, 2, 2, mode >> 1);
    field(data, offset + 4, 4, 4, temp >> 2);
    for (var i = offset; i < offset + 6; i += 2) {
      data[i + 1] = data[i] ^ 0xFF;
    }
  }
  field(data, 13, 0, 1, mode);
  field(data, 13, 1, 6, fan);
  field(data, 14, 5, 1, temp);
  field(data, 14, 7, 1, quiet);
  field(data, 15, 0, 1, fahrenheit);
  field(data, 15, 4, 1, temp >> 1);
  data[17] = byteSum(data.skip(12).take(5));
  return _emit(data);
}

List<int> _emit(List<int> data) {
  final writer = PulseWriter();
  for (var i = 0; i < data.length; i += 6) {
    appendFrame(
      writer,
      data.skip(i).take(6),
      headerMark: 4366,
      headerSpace: 4415,
      bitMark: 456,
      oneSpace: 1645,
      zeroSpace: 610,
      gap: i + 6 == data.length ? 105235 : 5235,
      lsbFirst: false,
    );
  }
  return writer.finish();
}
