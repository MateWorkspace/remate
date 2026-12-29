import '../utils/pulse_writer.dart';
import 'nec.dart' show appendNecBurst;

List<int> encodeButton(String button) {
  final data = switch (button) {
    'powerToggle' => 0x7F,
    _ => throw UnsupportedError(
      'AIWA_RC_T501 has no documented waveform for "$button".',
    ),
  };

  const prefix = 0x1D8113F;
  final frame = (prefix << 16) | (data << 1) | 1;
  final writer = PulseWriter();
  appendNecBurst(writer, frame, 42, repeat: true);
  return writer.finish();
}
