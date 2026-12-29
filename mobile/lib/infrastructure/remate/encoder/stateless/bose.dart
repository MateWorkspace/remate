import '../utils/pulse_writer.dart';

List<int> encodeButton(String button) {
  final data = switch (button) {
    'powerOn' => 0xCD32,
    'mute' => 0x7F80,
    _ => throw UnsupportedError(
      'BOSE has no documented waveform for "$button".',
    ),
  };
  final writer = PulseWriter()
    ..mark(1100)
    ..space(1350)
    ..bits(
      data,
      16,
      oneMark: 555,
      oneSpace: 1435,
      zeroMark: 555,
      zeroSpace: 500,
      lsbFirst: true,
    )
    ..mark(555)
    ..space(100000);
  return writer.finish();
}
