import '../utils/pulse_writer.dart';
import '../utils/frame.dart';

List<int> emitHaier(List<int> data) {
  final writer = PulseWriter();
  writer.mark(3000);
  writer.space(3000);
  appendFrame(
    writer,
    data,
    headerMark: 3000,
    headerSpace: 4300,
    bitMark: 520,
    oneSpace: 1650,
    zeroSpace: 650,
    gap: 150000,
    lsbFirst: false,
  );
  return writer.finish();
}

bool changed(
  Map<String, Object?> target,
  Map<String, Object?>? previous,
  String key,
  Object? reset,
) => (target[key] ?? reset) != (previous?[key] ?? reset);
