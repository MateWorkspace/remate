import '../utils/pulse_writer.dart';
import 'nec.dart' show appendNecBurst;

List<int> encodeButton(String button) {
  final data = switch (button) {
    'powerOn' => 0xC1A28877,
    _ => throw UnsupportedError(
      'SHERWOOD has no documented waveform for "$button".',
    ),
  };

  final writer = PulseWriter();
  appendNecBurst(writer, data, 32, repeat: true);
  return writer.finish();
}
