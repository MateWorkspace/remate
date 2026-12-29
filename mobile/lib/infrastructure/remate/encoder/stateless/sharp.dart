import '../utils/pulse_writer.dart';

List<int> encodeButton(String button) {
  final data = switch (button) {
    'powerOn' => 0x454A,
    _ => throw UnsupportedError(
      'SHARP has no documented waveform for "$button".',
    ),
  };

  final writer = PulseWriter();
  appendSharpPair(writer, data);
  return writer.finish();
}

/// Emits the primary 15-bit frame and the frame with inverted command bits.
void appendSharpPair(PulseWriter writer, int data) {
  for (final frame in [data, data ^ 0x03FF]) {
    writer
      ..bits(
        frame,
        15,
        oneMark: 260,
        oneSpace: 1820,
        zeroMark: 260,
        zeroSpace: 780,
      )
      ..mark(260)
      ..space(43602);
  }
}
