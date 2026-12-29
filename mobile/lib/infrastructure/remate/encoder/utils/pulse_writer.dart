/// Builds an alternating mark/space waveform in microseconds.
final class PulseWriter {
  final _durations = <int>[];

  void mark(int duration) => _append(duration, mark: true);

  void space(int duration) => _append(duration, mark: false);

  void bits(
    int value,
    int count, {
    required int oneMark,
    required int oneSpace,
    required int zeroMark,
    required int zeroSpace,
    bool lsbFirst = false,
  }) {
    RangeError.checkValueInInterval(count, 0, 64, 'count');
    for (var i = 0; i < count; i++) {
      final shift = lsbFirst ? i : count - 1 - i;
      final one = ((value >> shift) & 1) != 0;
      mark(one ? oneMark : zeroMark);
      space(one ? oneSpace : zeroSpace);
    }
  }

  void _append(int duration, {required bool mark}) {
    if (duration < 0) throw ArgumentError.value(duration, 'duration');
    if (duration == 0 || (!mark && _durations.isEmpty)) return;
    if (_durations.isNotEmpty && _durations.length.isOdd == mark) {
      _durations[_durations.length - 1] += duration;
    } else {
      _durations.add(duration);
    }
  }

  List<int> finish() => List<int>.of(_durations);
}
