import '../utils/pulse_writer.dart';

List<int> encodeButton(String button) {
  final data = switch (button) {
    'powerOn' => 0xC2B8,
    _ => throw UnsupportedError(
      'JVC has no documented waveform for "$button".',
    ),
  };
  final writer = PulseWriter()
    ..mark(8400)
    ..space(4200)
    ..bits(
      data,
      16,
      oneMark: 525,
      oneSpace: 1725,
      zeroMark: 525,
      zeroSpace: 525,
    )
    ..mark(525)
    ..space(21675);
  return writer.finish();
}
