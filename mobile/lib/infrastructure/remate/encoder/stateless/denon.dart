import '../utils/pulse_writer.dart';
import 'panasonic.dart' show appendPanasonicFrame;
import 'sharp.dart' show appendSharpPair;

List<int> encodeButton(String button) {
  final data = switch (button) {
    'powerOn' => 0x2278,
    'ecoModeAuto' => 0x2A4C028D6CE3,
    _ => throw UnsupportedError(
      'DENON has no documented waveform for "$button".',
    ),
  };

  final writer = PulseWriter();
  if (button == 'powerOn') {
    appendSharpPair(writer, data);
  } else {
    appendPanasonicFrame(writer, data, 48);
  }
  return writer.finish();
}
