import '../utils/pulse_writer.dart';
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

const supportedStates = <String>{
  'power',
  'temperature',
  'mode',
  'fanSpeed',
  'swing',
  'display',
  'quiet',
  'powerful',
  'breeze',
  'econo',
  'ion',
  'cleanToggle',
  'beepToggle',
  'sleepEnabled',
  'onTimer',
  'offTimer',
  'sleepTimer',
};
const _middle = [0x01, 0xd2, 0x0f, 0, 0, 0, 0];

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  final power = _flag(target, 'power');
  final previousPower = previous?['power'];
  if (previousPower != null && previousPower is! bool) {
    throw ArgumentError.value(previousPower, 'previousState.power');
  }
  if (previousPower == null) {
    if (!power) {
      throw ArgumentError(
        'SAMSUNG_AC requires previousState.power to resolve power changes.',
      );
    }
  } else if (power != previousPower) {
    return _powerPulses(power);
  }
  final display = _flag(target, 'display');
  final quiet = _flag(target, 'quiet');
  final powerful = _flag(target, 'powerful');
  final breeze = _flag(target, 'breeze');
  final econo = _flag(target, 'econo');
  final ion = _flag(target, 'ion');
  final clean = _flag(target, 'cleanToggle');
  final beep = _flag(target, 'beepToggle');
  final sleepEnabled = _flag(target, 'sleepEnabled');
  final onTimer = _number(target, 'onTimer', 0, 1440, step: 10);
  final offTimer = _number(target, 'offTimer', 0, 1440, step: 10);
  final sleepTimer = _number(target, 'sleepTimer', 0, 1440, step: 10);
  final temperature = _number(target, 'temperature', 16, 30);
  final mode = const {
    'auto': 0,
    'cool': 1,
    'dry': 2,
    'fan': 3,
    'heat': 4,
  }[target['mode']];
  var fan = const {
    'auto': 0,
    'low': 2,
    'medium': 4,
    'high': 5,
    'turbo': 7,
  }[target['fanSpeed']];
  var swing = const {
    'off': 7,
    'vertical': 2,
    'horizontal': 3,
    'both': 4,
  }[target['swing']];
  if (mode == null) throw ArgumentError.value(target['mode'], 'mode');
  if (fan == null) throw ArgumentError.value(target['fanSpeed'], 'fanSpeed');
  if (swing == null) throw ArgumentError.value(target['swing'], 'swing');
  if ([powerful, breeze, econo].where((enabled) => enabled).length > 1 ||
      (powerful && quiet)) {
    throw ArgumentError(
      'SAMSUNG_AC selected fan features are mutually exclusive',
    );
  }
  if (mode == 0 && (powerful || breeze || econo)) {
    throw ArgumentError(
      'SAMSUNG_AC powerful, breeze and econo require a non-auto mode',
    );
  }

  final sleep = sleepEnabled || sleepTimer > 0;
  if (sleep && (onTimer != 0 || (sleepTimer != 0 && offTimer != 0))) {
    throw ArgumentError(
      'SAMSUNG_AC sleep conflicts with the on timer or a second off timer',
    );
  }
  final effectiveOff = sleepTimer > 0 ? sleepTimer : offTimer;
  if (sleep && effectiveOff == 0) {
    throw ArgumentError('SAMSUNG_AC sleep requires a timer duration');
  }

  if (mode == 0) {
    fan = 6;
  } else if (powerful) {
    fan = 7;
  } else if (quiet || breeze || econo) {
    fan = 0;
  }
  if (breeze) swing = swing == 3 || swing == 4 ? 3 : 7;
  if (econo) swing = swing == 3 || swing == 4 ? 4 : 2;

  const stableFields = [
    'power',
    'onTimer',
    'offTimer',
    'sleepTimer',
    'sleepEnabled',
  ];
  final extended =
      previous == null ||
      stableFields.any((name) => target[name] != previous[name]);
  final first = [
    0x02,
    0x02,
    0,
    0,
    0,
    (quiet ? 0x20 : 0) | (sleep ? 0x10 : 0),
    power ? 0xf0 : 0xc0,
  ];
  final last = [
    1,
    2,
    0x80 | (swing << 4),
    0x61 |
        (display ? 0x10 : 0) |
        ((powerful
                ? 3
                : breeze
                ? 5
                : econo
                ? 7
                : 0) <<
            1) |
        (clean ? 0x80 : 0),
    ((temperature - 16) << 4) | (clean ? 2 : 0) | (ion ? 1 : 0),
    (mode << 4) | (fan << 1) | 1,
    (power ? 0xf0 : 0xc0) | (beep ? 4 : 0),
  ];
  final middle = [..._middle];
  if (extended) {
    final offHours = effectiveOff == 1440 ? 0 : effectiveOff ~/ 60;
    final onHours = onTimer == 1440 ? 0 : onTimer ~/ 60;
    middle[2] |= ((effectiveOff % 60 ~/ 10) << 4) | ((offHours & 1) << 7);
    middle[3] =
        ((onTimer % 60 ~/ 10) << 4) | ((onHours & 1) << 7) | (offHours >> 1);
    middle[4] = onHours >> 1;
    middle[5] =
        (effectiveOff == 1440 ? 1 : 0) |
        (onTimer > 0 ? 2 : 0) |
        (effectiveOff > 0 ? 4 : 0) |
        (sleep ? 8 : 0) |
        (onTimer == 1440 ? 16 : 0);
  }
  final sections = [first, if (extended) middle, last];
  for (final section in sections) {
    _checksum(section);
  }
  return _pulses(sections);
}

List<int> _powerPulses(bool power) {
  if (power) {
    return _pulses(const [
      [0x02, 0x92, 0x0f, 0, 0, 0, 0xf0],
      _middle,
      [1, 0xe2, 0xfe, 0x71, 0x80, 0x11, 0xf0],
    ]);
  }
  return _pulses(const [
    [0x02, 0xb2, 0x0f, 0, 0, 0, 0xc0],
    _middle,
    [1, 2, 0xff, 0x71, 0x80, 0x11, 0xc0],
  ]);
}

bool _flag(Map<String, Object?> target, String name) {
  final value = target[name];
  if (value is! bool) throw ArgumentError.value(value, name);
  return value;
}

int _number(
  Map<String, Object?> target,
  String name,
  int min,
  int max, {
  int step = 1,
}) {
  final value = target[name];
  if (value is! int ||
      value < min ||
      value > max ||
      (value - min) % step != 0) {
    throw ArgumentError.value(
      value,
      name,
      'Expected $min-$max in steps of $step',
    );
  }
  return value;
}

// IRremoteESP8266 IRSamsungAc::calcSectionChecksum.
void _checksum(List<int> section) {
  section[1] &= 0x0f;
  section[2] &= 0xf0;
  var checksum = 0xff;
  for (final byte in section) {
    for (var bit = 0; bit < 8; bit++) {
      checksum -= (byte >> bit) & 1;
    }
  }
  section[1] |= (checksum & 0xf) << 4;
  section[2] |= checksum >> 4;
}

List<int> _pulses(List<List<int>> sections) {
  final writer = PulseWriter()
    ..mark(690)
    ..space(17844);
  for (var index = 0; index < sections.length; index++) {
    writer
      ..mark(3086)
      ..space(8864);
    for (final byte in sections[index]) {
      writer.bits(
        byte,
        8,
        oneMark: 586,
        oneSpace: 1432,
        zeroMark: 586,
        zeroSpace: 436,
        lsbFirst: true,
      );
    }
    writer
      ..mark(586)
      ..space(index == sections.length - 1 ? 100000 : 2886);
  }
  return writer.finish();
}
