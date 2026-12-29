import 'pulse_writer.dart';

/// Common leader, bit symbols and footer for a single burst.
final class FrameTiming {
  const FrameTiming(
    this.headerMark,
    this.headerSpace,
    this.oneMark,
    this.oneSpace,
    this.zeroMark,
    this.zeroSpace,
    this.footerMark,
    this.gap,
  );

  final int headerMark;
  final int headerSpace;
  final int oneMark;
  final int oneSpace;
  final int zeroMark;
  final int zeroSpace;
  final int footerMark;
  final int gap;

  void writeWord(
    PulseWriter writer,
    int value,
    int bits, {
    bool lsbFirst = true,
  }) {
    writer
      ..mark(headerMark)
      ..space(headerSpace);
    _writeBits(writer, value, bits, lsbFirst);
    writer
      ..mark(footerMark)
      ..space(gap);
  }

  void writeBytes(
    PulseWriter writer,
    Iterable<int> bytes, {
    bool lsbFirst = true,
  }) {
    writer
      ..mark(headerMark)
      ..space(headerSpace);
    for (final value in bytes) {
      _writeBits(writer, value, 8, lsbFirst);
    }
    writer
      ..mark(footerMark)
      ..space(gap);
  }

  void _writeBits(PulseWriter writer, int value, int bits, bool lsbFirst) =>
      writer.bits(
        value,
        bits,
        oneMark: oneMark,
        oneSpace: oneSpace,
        zeroMark: zeroMark,
        zeroSpace: zeroSpace,
        lsbFirst: lsbFirst,
      );
}

int withBits(int word, int offset, int width, int value) {
  final mask = (1 << width) - 1;
  RangeError.checkValueInInterval(value, 0, mask);
  return (word & ~(mask << offset)) | (value << offset);
}

int bit(bool value) => value ? 1 : 0;

int byteSum(Iterable<int> bytes, [int initial = 0]) =>
    bytes.fold(initial, (sum, byte) => sum + byte) & 0xff;

void field(List<int> data, int index, int offset, int width, int value) {
  final mask = (1 << width) - 1;
  data[index] = (data[index] & ~(mask << offset)) | ((value & mask) << offset);
}

void appendFrame(
  PulseWriter writer,
  Iterable<int> data, {
  required int headerMark,
  required int headerSpace,
  required int bitMark,
  required int oneSpace,
  required int zeroSpace,
  int? footerMark,
  int gap = 100000,
  bool lsbFirst = true,
}) {
  if (headerMark > 0) writer.mark(headerMark);
  if (headerSpace > 0) writer.space(headerSpace);
  for (final byte in data) {
    writer.bits(
      byte,
      8,
      oneMark: bitMark,
      oneSpace: oneSpace,
      zeroMark: bitMark,
      zeroSpace: zeroSpace,
      lsbFirst: lsbFirst,
    );
  }
  writer.mark(footerMark ?? bitMark);
  writer.space(gap);
}

int reverseBits(int value, int count) {
  var result = 0;
  for (var bit = 0; bit < count; bit++) {
    result = (result << 1) | ((value >> bit) & 1);
  }
  return result;
}

void invertBytePairs(List<int> data, int start) {
  for (var i = start; i + 1 < data.length; i += 2) {
    data[i + 1] = data[i] ^ 0xFF;
  }
}
