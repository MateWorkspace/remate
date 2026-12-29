import '../utils/pulse_writer.dart';

List<int> encodeButton(String button) {
  final data = switch (button) {
    'powerOn' => 0xE0E09966,
    _ => throw UnsupportedError(
      'SAMSUNG has no documented waveform for "$button".',
    ),
  };
  final writer = PulseWriter()
    ..mark(4480)
    ..space(4480)
    ..bits(
      data,
      32,
      oneMark: 560,
      oneSpace: 1680,
      zeroMark: 560,
      zeroSpace: 560,
    )
    ..mark(560)
    ..space(47040);
  return writer.finish();
}
