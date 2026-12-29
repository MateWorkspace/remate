import '../utils/pulse_writer.dart';
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

const daikinCore = <String>{'power', 'mode', 'temperature', 'fanSpeed'};
const supportedStates = <String>{
  ...daikinCore,
  'verticalSwing',
  'horizontalSwing',
  'powerful',
  'quiet',
  'sensor',
  'econo',
  'comfort',
  'mold',
  'weeklyTimer',
  'clock',
  'currentDay',
  'onTimer',
  'offTimer',
  'onTimerEnabled',
  'offTimerEnabled',
};

const daikinModes = {'auto': 0, 'dry': 2, 'cool': 3, 'heat': 4, 'fan': 6};
const daikinFans = {
  'minimum': 3,
  'low': 4,
  'medium': 5,
  'high': 6,
  'maximum': 7,
  'auto': 10,
  'quiet': 11,
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  final fields = DaikinFields(target);
  final clock = fields.number('clock', 0, 1439);
  final day = target['currentDay'] == null
      ? 0
      : fields.number('currentDay', 1, 7);
  final on = fields.flag('onTimerEnabled', 2);
  final off = fields.flag('offTimerEnabled', 4);
  final onTime = on == 0 ? 0x600 : fields.number('onTimer', 0, 1439);
  final offTime = off == 0 ? 0x600 : fields.number('offTimer', 0, 1439);
  final powerful = fields.flag('powerful');
  final quiet = fields.flag('quiet', 0x20);
  final econo = fields.flag('econo', 4);
  if (powerful != 0 && (quiet != 0 || econo != 0)) {
    throw ArgumentError('DAIKIN powerful conflicts with quiet and econo');
  }
  final state = [
    0x11,
    0xda,
    0x27,
    0,
    0xc5,
    0,
    fields.flag('comfort', 0x10),
    0,
    0x11,
    0xda,
    0x27,
    0,
    0x42,
    clock & 0xff,
    (clock >> 8) | (day << 3),
    0,
    0x11,
    0xda,
    0x27,
    0,
    0,
    8 | (fields.mode << 4) | fields.flag('power') | on | off,
    fields.halfTemperature(),
    0,
    (fields.fan << 4) | fields.flag('verticalSwing', 15),
    fields.flag('horizontalSwing', 15),
    onTime & 0xff,
    (onTime >> 8) | ((offTime & 0xf) << 4),
    offTime >> 4,
    powerful | quiet,
    0,
    0xc0,
    fields.flag('sensor', 2) |
        econo |
        (0x80 ^ fields.flag('weeklyTimer', 0x80)),
    fields.flag('mold', 2),
    0,
  ];
  final writer = PulseWriter();
  const timing = DaikinTiming(3650, 1623, 428, 1280, 428, 29428);
  timing.preamble(writer);
  timing.send(writer, state, [8, 8, 19]);
  return writer.finish();
}

final class DaikinFields {
  const DaikinFields(this.values);

  final Map<String, Object?> values;

  int get mode => option('mode', daikinModes);
  int get fan => option('fanSpeed', daikinFans);

  int flag(String name, [int mask = 1]) {
    final value = values[name];
    if (value is! bool) throw ArgumentError.value(value, name);
    return value ? mask : 0;
  }

  int option(String name, Map<String, int> options) {
    final value = values[name];
    if (value == null) throw ArgumentError.notNull(name);
    final code = options[value];
    if (code == null) throw ArgumentError.value(value, name);
    return code;
  }

  int number(String name, int minimum, int maximum, [int step = 1]) {
    final value = values[name];
    if (value == null) throw ArgumentError.notNull(name);
    if (value is! int ||
        value < minimum ||
        value > maximum ||
        (value - minimum) % step != 0) {
      throw ArgumentError.value(
        value,
        name,
        'Expected $minimum–$maximum in steps of $step',
      );
    }
    return value;
  }

  int halfTemperature([int minimum = 10]) {
    final value = values['temperature'];
    if (value == null) throw ArgumentError.notNull('temperature');
    if (value is! num ||
        !value.isFinite ||
        value < minimum ||
        value > 32 ||
        (value * 2) % 1 != 0) {
      throw ArgumentError.value(
        value,
        'temperature',
        'Expected $minimum–32 °C in half-degree steps',
      );
    }
    return (value * 2).toInt();
  }
}

// Send buffers LSB first, with a sum byte at the end of each section.
final class DaikinTiming {
  const DaikinTiming(
    this.leaderMark,
    this.leaderSpace,
    this.bitMark,
    this.oneSpace,
    this.zeroSpace,
    this.gap,
  );

  final int leaderMark;
  final int leaderSpace;
  final int bitMark;
  final int oneSpace;
  final int zeroSpace;
  final int gap;

  void preamble(PulseWriter writer, {int? pause}) {
    writer.bits(
      0,
      5,
      oneMark: bitMark,
      oneSpace: oneSpace,
      zeroMark: bitMark,
      zeroSpace: zeroSpace,
    );
    writer
      ..mark(bitMark)
      ..space(pause ?? gap);
  }

  void send(PulseWriter writer, List<int> state, List<int> lengths) {
    var start = 0;
    for (final length in lengths) {
      final end = start + length;
      state[end - 1] =
          state
              .getRange(start, end - 1)
              .fold(0, (int sum, int byte) => sum + byte) &
          0xff;
      section(writer, state.getRange(start, end));
      start = end;
    }
  }

  void section(PulseWriter writer, Iterable<int> data, {int? footerMark}) {
    writer
      ..mark(leaderMark)
      ..space(leaderSpace);
    for (final byte in data) {
      writer.bits(
        byte,
        8,
        oneMark: bitMark,
        oneSpace: oneSpace,
        zeroMark: bitMark,
        zeroSpace: zeroSpace,
        lsbFirst: true,
      );
    }
    writer
      ..mark(footerMark ?? bitMark)
      ..space(gap);
  }
}

int daikinBcd(int value) => ((value ~/ 10) << 4) | (value % 10);

int daikinNibbleSum(Iterable<int> bytes) =>
    bytes.fold(0, (int sum, int byte) => sum + (byte >> 4) + (byte & 0xf));
