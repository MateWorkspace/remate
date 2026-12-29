import '../utils/pulse_writer.dart';

List<int> encodeButton(String button) {
  final data = switch (button) {
    'powerOn' => 0x750,
    _ => throw UnsupportedError(
      'SONY has no documented waveform for "$button".',
    ),
  };
  final writer = PulseWriter();
  for (var frame = 0; frame < 3; frame++) {
    writer
      ..mark(2400)
      ..space(600)
      ..bits(
        data,
        12,
        oneMark: 1200,
        oneSpace: 600,
        zeroMark: 600,
        zeroSpace: 600,
      )
      ..space(24600);
  }
  return writer.finish();
}
