import '../utils/pulse_writer.dart';

List<int> encodeButton(String button) {
  final data = switch (button) {
    'ok' => 0x8807,
    'left' => 0x6C0E,
    'digit0' => 0x0000,
    _ => throw UnsupportedError(
      'GICABLE has no documented waveform for "$button".',
    ),
  };

  const framePeriod = 99600;
  final writer = PulseWriter()
    ..mark(9000)
    ..space(4400);

  var elapsed = 9000 + 4400;
  for (var bit = 15; bit >= 0; bit--) {
    final space = (data & (1 << bit)) == 0 ? 2200 : 4400;
    writer
      ..mark(550)
      ..space(space);
    elapsed += 550 + space;
  }

  writer
    ..mark(550)
    ..space(framePeriod - elapsed - 550)
    ..mark(9000)
    ..space(2200)
    ..mark(550)
    ..space(framePeriod - 9000 - 2200 - 550);
  return writer.finish();
}
