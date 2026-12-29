import '../utils/pulse_writer.dart';

List<int> encodeButton(String button) {
  final data = switch (button) {
    'digit1AndOk' => 0x87,
    'ok' => 0xD4,
    _ => throw UnsupportedError(
      'MULTIBRACKETS has no documented waveform for "$button".',
    ),
  };
  final writer = PulseWriter();
  for (var frame = 0; frame < 2; frame++) {
    writer.mark(15000);
    for (var bit = 7; bit >= 0; bit--) {
      if ((data & (1 << bit)) != 0) {
        writer.mark(5000);
      } else {
        writer.space(5000);
      }
    }
    writer.space(30000);
  }
  return writer.finish();
}
