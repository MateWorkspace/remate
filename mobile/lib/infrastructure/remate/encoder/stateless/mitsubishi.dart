import '../utils/pulse_writer.dart';

List<int> encodeButton(String button) {
  final data = switch (button) {
    'powerOn' => 0xE242,
    _ => throw UnsupportedError(
      'MITSUBISHI has no documented waveform for "$button".',
    ),
  };
  final writer = PulseWriter();
  for (var frame = 0; frame < 2; frame++) {
    writer
      ..bits(
        data,
        16,
        oneMark: 300,
        oneSpace: 2100,
        zeroMark: 300,
        zeroSpace: 900,
      )
      ..mark(300)
      ..space(28080);
  }
  return writer.finish();
}
