import '../utils/pulse_writer.dart';

List<int> encodeButton(String button) {
  final data = switch (button) {
    'powerOff' => 0x0D5F2A,
    'volumeUp' => 0x0D0F2F,
    _ => throw UnsupportedError(
      'NIKAI has no documented waveform for "$button".',
    ),
  };
  final writer = PulseWriter()
    ..mark(4000)
    ..space(4000)
    ..bits(
      data,
      24,
      oneMark: 500,
      oneSpace: 1000,
      zeroMark: 500,
      zeroSpace: 2000,
    )
    ..mark(500)
    ..space(8500);
  return writer.finish();
}
