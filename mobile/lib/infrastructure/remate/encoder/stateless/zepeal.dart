import '../utils/pulse_writer.dart';

List<int> encodeButton(String button) {
  final data = switch (button) {
    'fanSpeed' => 0x6C82,
    'powerToggle' => 0x6C81,
    'rhythmSleepMode' => 0x6C84,
    'offTimer' => 0x6C88,
    'onTimer' => 0x6CC3,
    _ => throw UnsupportedError(
      'ZEPEAL has no documented waveform for "$button".',
    ),
  };
  final writer = PulseWriter();
  for (var frame = 0; frame < 5; frame++) {
    writer
      ..mark(2330)
      ..space(3380)
      ..bits(
        data,
        16,
        oneMark: 1300,
        oneSpace: 420,
        zeroMark: 420,
        zeroSpace: 1300,
      )
      ..mark(420)
      ..space(6750);
  }
  return writer.finish();
}
