import 'dart:math';

import '../utils/pulse_writer.dart';

List<int> encodeButton(String button) {
  final (data, bitCount) = switch (button) {
    'nightCh3' => (0x344A907CEC, 40),
    'powerOn' => (0x400401007C7D, 48),
    _ => throw UnsupportedError(
      'PANASONIC has no documented waveform for "$button".',
    ),
  };

  final writer = PulseWriter();
  appendPanasonicFrame(writer, data, bitCount);
  return writer.finish();
}

/// Emits the MSB-first IRremoteESP8266 Panasonic wire representation.
void appendPanasonicFrame(PulseWriter writer, int data, int bitCount) {
  writer
    ..mark(3456)
    ..space(1728);

  var elapsed = 3456 + 1728;
  for (var bit = bitCount - 1; bit >= 0; bit--) {
    final space = (data & (1 << bit)) == 0 ? 432 : 1296;
    writer
      ..mark(432)
      ..space(space);
    elapsed += 432 + space;
  }

  writer
    ..mark(432)
    ..space(max(74736, 163296 - elapsed - 432));
}
