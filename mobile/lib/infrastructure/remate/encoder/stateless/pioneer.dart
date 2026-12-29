import '../utils/pulse_writer.dart';

List<int> encodeButton(String button) {
  final (first, second) = switch (button) {
    'spotify' => (0xA55A6A95, 0xF50A04FB),
    'source' => (0x659A05FA, 0xF50AC53A),
    'powerToggle' => (0xA55A38C7, 0xA55A38C7),
    _ => throw UnsupportedError(
      'PIONEER has no documented waveform for "$button".',
    ),
  };

  final writer = PulseWriter();
  for (final section in [first, second]) {
    writer
      ..mark(8506)
      ..space(4191)
      ..bits(
        section,
        32,
        oneMark: 568,
        oneSpace: 1542,
        zeroMark: 568,
        zeroSpace: 487,
      )
      ..mark(568)
      ..space(25181);
  }
  return writer.finish();
}
