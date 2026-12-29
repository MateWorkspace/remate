import '../utils/pulse_writer.dart';
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

const supportedStates = <String>{
  'power',
  'mode',
  'temperature',
  'temperatureUnit',
  'fanSpeed',
  'sleep',
  'quiet',
  'sensorEnabled',
  'sensorTemperature',
  'onTimer',
  'offTimer',
  'econoToggle',
  'lightToggle',
  'turboToggle',
  'cleanToggle',
  'heat8CToggle',
  'verticalSwingToggle',
};

const _toggleCommands = {
  'econoToggle': 'econoToggle',
  'turboToggle': 'turboToggle',
  'lightToggle': 'displayLightToggle',
  'cleanToggle': 'selfCleanToggle',
  'heat8CToggle': 'eightDegreeHeatToggle',
  'verticalSwingToggle': 'verticalSwingStep',
};

const _buttons = <String, int>{
  'verticalSwingStep': 0xa201ffffff7c,
  'econoToggle': 0xa202ffffff7e,
  'displayLightToggle': 0xa208ffffff75,
  'turboToggle': 0xa209ffffff74,
  'selfCleanToggle': 0xa20dffffff70,
  'eightDegreeHeatToggle': 0xa20fffffff73,
  'quietOn': 0xa212ffffff6e,
  'quietOff': 0xa213ffffff6f,
};

bool usePrevious(String key, Map<String, Object?> target) {
  final requestedTimer = target['onTimer'];
  final setsTimer = requestedTimer is num && requestedTimer > 0;
  if (key == 'sensorTemperature' &&
      (target['sensorEnabled'] == false || setsTimer)) {
    return false;
  }
  if (key == 'sensorEnabled' && setsTimer) return false;
  if (key == 'onTimer' && target['sensorEnabled'] == true) return false;
  return true;
}

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(
    protocol,
    rawTarget,
    previous,
    supportedStates,
    usePrevious: usePrevious,
  );
  final power = _flag(target, 'power');
  final sleep = _flag(target, 'sleep');
  final quiet = _flag(target, 'quiet');
  final enabled = _flag(target, 'sensorEnabled');
  final temperature = _number(target, 'temperature', 17, 30);
  final onTimer = _number(target, 'onTimer', 0, 1440);
  final offTimer = _number(target, 'offTimer', 0, 1440);
  if (onTimer % 30 != 0 || offTimer % 30 != 0) {
    throw ArgumentError('MIDEA timers require 30-minute intervals');
  }

  final unit = target['temperatureUnit'];
  if (unit != 'celsius' && unit != 'fahrenheit') {
    throw ArgumentError.value(unit, 'temperatureUnit');
  }
  final fahrenheit = unit == 'fahrenheit';
  final mode = const {
    'cool': 0,
    'dry': 1,
    'auto': 2,
    'heat': 3,
    'fan': 4,
  }[target['mode']];
  final fan = const {
    'auto': 0,
    'low': 1,
    'medium': 2,
    'high': 3,
  }[target['fanSpeed']];
  if (mode == null) throw ArgumentError.value(target['mode'], 'mode');
  if (fan == null) throw ArgumentError.value(target['fanSpeed'], 'fanSpeed');

  final sensor = target['sensorTemperature'];
  if (sensor != null && (sensor is! int || sensor < 0 || sensor > 37)) {
    throw ArgumentError.value(sensor, 'sensorTemperature', 'Expected 0-37 °C');
  }
  if (enabled && (sensor == null || onTimer != 0)) {
    throw ArgumentError(
      'MIDEA sensor operation requires a temperature and the on timer disabled',
    );
  }
  if (!enabled && sensor != null) {
    throw ArgumentError('MIDEA sensor temperature requires sensorEnabled');
  }

  final directCommands = <int>[];
  for (final entry in _toggleCommands.entries) {
    if (!_changedBool(entry.key, target, previous)) {
      continue;
    }
    final active = _flag(target, entry.key);
    if (active && entry.key == 'cleanToggle' && mode > 2 ||
        active && entry.key == 'heat8CToggle' && mode != 3) {
      throw ArgumentError.value(
        target['mode'],
        'mode',
        'MIDEA mode is incompatible with ${entry.key}',
      );
    }
    directCommands.add(_buttons[entry.value]!);
  }
  if (_changedBool('quiet', target, previous)) {
    directCommands.add(_buttons[quiet ? 'quietOn' : 'quietOff']!);
  }
  if (directCommands.isNotEmpty) {
    final writer = PulseWriter();
    for (final command in directCommands) {
      _send(writer, command);
    }
    return writer.finish();
  }

  final tempCode = fahrenheit
      ? temperature * 9 ~/ 5 + 32 - 62
      : temperature - 17;
  final sensorCode = enabled
      ? (fahrenheit ? (sensor as int) * 9 ~/ 5 : sensor as int) + 1
      : (onTimer == 0 ? 127 : ((onTimer ~/ 30 - 1) << 1) | 1);

  final bytes = [
    enabled ? 0xa4 : 0xa1,
    (power ? 0x80 : 0) | (sleep ? 0x40 : 0) | (fan << 3) | mode,
    0x40 | (fahrenheit ? 0x20 : 0) | tempCode,
    (enabled ? 0 : 0x80) | ((offTimer == 0 ? 63 : offTimer ~/ 30 - 1) << 1) | 1,
    (enabled ? 0 : 0x80) | sensorCode,
  ];
  final sum = bytes.fold(0, (int sum, int byte) => sum + _reverse(byte));
  final raw = [
    ...bytes,
    _reverse((-sum) & 0xff),
  ].fold(0, (int raw, int byte) => (raw << 8) | byte);
  final writer = PulseWriter();
  _send(writer, raw);
  return writer.finish();
}

bool _changedBool(
  String key,
  Map<String, Object?> target,
  Map<String, Object?>? previous,
) {
  final value = _flag(target, key);
  final previousValue = previous?[key];
  if (previousValue == null) {
    if (!value) return false;
    throw ArgumentError(
      'MIDEA requires previousState.$key to resolve action changes.',
    );
  }
  if (previousValue is! bool) {
    throw ArgumentError.value(previousValue, key);
  }
  return value != previousValue;
}

bool _flag(Map<String, Object?> target, String name) {
  final value = target[name];
  if (value is! bool) throw ArgumentError.value(value, name);
  return value;
}

int _number(Map<String, Object?> target, String name, int min, int max) {
  final value = target[name];
  if (value is! int || value < min || value > max) {
    throw ArgumentError.value(value, name, 'Expected $min-$max');
  }
  return value;
}

int _reverse(int byte) {
  var result = 0;
  for (var bit = 0; bit < 8; bit++) {
    result = (result << 1) | ((byte >> bit) & 1);
  }
  return result;
}

// IRremoteESP8266 ir_Midea.cpp, sendMidea.
void _send(PulseWriter writer, int raw) {
  for (final data in [raw, raw ^ 0xffffffffffff]) {
    writer
      ..mark(4480)
      ..space(4480);
    writer.bits(
      data,
      48,
      oneMark: 560,
      oneSpace: 1680,
      zeroMark: 560,
      zeroSpace: 560,
    );
    writer
      ..mark(560)
      ..space(5600);
  }
  writer.space(100000);
}
