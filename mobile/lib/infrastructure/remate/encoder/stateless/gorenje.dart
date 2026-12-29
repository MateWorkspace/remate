import '../utils/pulse_writer.dart';

List<int> encodeButton(String button) {
  final data = switch (button) {
    'power' => 0x02,
    'fanSpeedDown' => 0x08,
    'fanSpeedUp' => 0x04,
    'lightToggle' => 0x10,
    'lightDown' => 0x20,
    'lightUp' => 0x01,
    _ => throw UnsupportedError(
      'GORENJE has no documented waveform for "$button".',
    ),
  };
  final writer = PulseWriter()
    ..bits(
      data,
      8,
      oneMark: 1300,
      oneSpace: 5700,
      zeroMark: 1300,
      zeroSpace: 1700,
    )
    ..mark(1300)
    ..space(100000);
  return writer.finish();
}
