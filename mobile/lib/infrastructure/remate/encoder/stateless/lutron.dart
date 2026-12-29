import '../utils/pulse_writer.dart';

List<int> encodeButton(String button) {
  final data = switch (button) {
    'fullOff' => 0x7F88BD120,
    _ => throw UnsupportedError(
      'LUTRON has no documented waveform for "$button".',
    ),
  };
  final writer = PulseWriter();
  writer.mark(2288);
  for (var bit = 34; bit >= 0; bit--) {
    if ((data & (1 << bit)) != 0) {
      writer.mark(2288);
    } else {
      writer.space(2288);
    }
  }
  writer.space(150000);
  return writer.finish();
}
