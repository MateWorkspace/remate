import '../utils/pulse_writer.dart';

List<int> encodeButton(String button) {
  final data = switch (button) {
    'powerOff' => 0x8000000058802,
    _ => throw UnsupportedError(
      'CLIMABUTLER has no documented waveform for "$button".',
    ),
  };
  final writer = PulseWriter()
    ..mark(511)
    ..space(3492)
    ..bits(
      data,
      52,
      oneMark: 511,
      oneSpace: 1540,
      zeroMark: 511,
      zeroSpace: 548,
    )
    ..mark(511)
    ..space(3492)
    ..mark(511)
    ..space(100000);
  return writer.finish();
}
