import 'dart:math';

import '../utils/pulse_writer.dart';

List<int> encodeButton(String button) {
  final data = switch (button) {
    'powerToggle' => 0x00FF609F,
    'white' => 0x00FF906F,
    'green' => 0x00FF9867,
    'blue' => 0x00FFD827,
    'pinkRed' => 0x00FF8877,
    'red' => 0x00FFA857,
    'lightGreen' => 0x00FFE817,
    'midBlue' => 0x00FF48B7,
    'pink' => 0x00FF6897,
    'orange' => 0x00FFB24D,
    'yellow' => 0x00FF00FF,
    'nightFade' => 0x00FF50AF,
    'nightTimer' => 0x00FF7887,
    'rainbow' => 0x00FF708F,
    'treeGrow' => 0x00FF58A7,
    'powerOn' => throw UnsupportedError(
      'NEC "powerOn" requires a model or address to choose between two different documented captures.',
    ),
    _ => throw UnsupportedError(
      'NEC has no documented waveform for "$button".',
    ),
  };

  final writer = PulseWriter();
  appendNecBurst(writer, data, 32);
  return writer.finish();
}

/// Emits an MSB-first IRremoteESP8266 NEC scalar, with an optional short repeat.
void appendNecBurst(
  PulseWriter writer,
  int data,
  int bitCount, {
  bool repeat = false,
}) {
  writer
    ..mark(8960)
    ..space(4480);

  var elapsed = 8960 + 4480;
  for (var bit = bitCount - 1; bit >= 0; bit--) {
    final space = (data & (1 << bit)) == 0 ? 560 : 1680;
    writer
      ..mark(560)
      ..space(space);
    elapsed += 560 + space;
  }

  writer
    ..mark(560)
    ..space(max(22400, 108080 - elapsed - 560));
  if (repeat) {
    writer
      ..mark(8960)
      ..space(2240)
      ..mark(560)
      ..space(96320);
  }
}
