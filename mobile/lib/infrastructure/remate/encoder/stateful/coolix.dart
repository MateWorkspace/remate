import '../utils/pulse_writer.dart';
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

const supportedStates = <String>{
  'power',
  'mode',
  'temperature',
  'fanSpeed',
  'zoneFollow',
  'sensorTemperature',
  'clean',
  'light',
  'sleep',
  'turbo',
  'verticalSwing',
};

const _commandCodes = {
  'powerOff': 0xb27be0,
  'swingToggle': 0xb26be0,
  'sleepToggle': 0xb2e003,
  'turboToggle': 0xb5f5a2,
  'displayLightToggle': 0xb5f5a5,
  'cleanToggle': 0xb5f5aa,
};

const _directStates = {
  'clean': 'cleanToggle',
  'light': 'displayLightToggle',
  'sleep': 'sleepToggle',
  'turbo': 'turboToggle',
  'verticalSwing': 'swingToggle',
};

const _celsiusCodes = [0, 1, 3, 2, 6, 7, 5, 4, 12, 13, 9, 8, 10, 11];

bool usePrevious(String key, Map<String, Object?> target) =>
    !(key == 'sensorTemperature' && target['zoneFollow'] == false);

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
  final power = target['power'];
  if (power is! bool) throw ArgumentError.value(power, 'power');

  final directCommands = <String>[];
  for (final entry in _directStates.entries) {
    final value = target[entry.key];
    if (value is! bool) throw ArgumentError.value(value, entry.key);
    final previousValue = previous?[entry.key];
    if (previousValue == null) {
      if (value) {
        throw ArgumentError(
          'COOLIX requires previousState.${entry.key} to resolve '
          '${entry.value}.',
        );
      }
    } else if (previousValue is! bool) {
      throw ArgumentError.value(previousValue, entry.key);
    } else if (value != previousValue) {
      directCommands.add(entry.value);
    }
  }

  if (!power) return _commandPulses('powerOff');
  if (directCommands.isNotEmpty) {
    final pulses = <int>[];
    for (final command in directCommands) {
      pulses.addAll(_commandPulses(command));
    }
    return pulses;
  }

  final temperature = target['temperature'];
  if (temperature is! int || temperature < 17 || temperature > 30) {
    throw ArgumentError.value(temperature, 'temperature', 'Expected 17-30 °C');
  }
  return coolixPulses(coolixSettings(target, _celsiusCodes[temperature - 17]));
}

List<int> _commandPulses(String command) {
  final raw = _commandCodes[command];
  if (raw == null) {
    throw UnsupportedError('COOLIX command $command is unavailable');
  }
  return coolixPulses(raw, copies: 2);
}

int coolixSettings(Map<String, Object?> target, int temperatureCode) {
  final mode = const {
    'cool': 0,
    'dry': 1,
    'auto': 2,
    'heat': 3,
    'fan': 1,
  }[target['mode']];
  if (mode == null) throw ArgumentError.value(target['mode'], 'mode');

  final follow = target['zoneFollow'];
  if (follow is! bool) throw ArgumentError.value(follow, 'zoneFollow');
  final sensor = target['sensorTemperature'];
  if (sensor != null && (sensor is! int || sensor < 0 || sensor > 30)) {
    throw ArgumentError.value(sensor, 'sensorTemperature', 'Expected 0-30 °C');
  }
  final followsSensor = follow || sensor != null;
  final fan = const {
    'low': 4,
    'medium': 2,
    'high': 1,
    'fixed': 7,
    'zonefollow': 6,
    'auto': 5,
  }[target['fanSpeed']];
  if (fan == null) throw ArgumentError.value(target['fanSpeed'], 'fanSpeed');

  final fanOnly = target['mode'] == 'fan';
  final actualFan = followsSensor
      ? 6
      : (fan == 5 && !fanOnly && (mode == 1 || mode == 2) ? 0 : fan);
  final actualTemperature = fanOnly ? 14 : temperatureCode;
  return 0xb20000 |
      (followsSensor ? 0x80002 : 0) |
      (actualFan << 13) |
      ((sensor as int? ?? 31) << 8) |
      (actualTemperature << 4) |
      (mode << 2);
}

// IRremoteESP8266 ir_Coolix.cpp, sendCOOLIX and sendCoolix48.
List<int> coolixPulses(int raw, {int copies = 2, int? fahrenheitRange}) {
  final writer = PulseWriter();
  for (var copy = 0; copy < copies; copy++) {
    writer
      ..mark(4692)
      ..space(4416);
    for (var shift = 16; shift >= 0; shift -= 8) {
      final byte = (raw >> shift) & 0xff;
      var inverse = byte ^ 0xff;
      if (shift == 16 && fahrenheitRange != null) {
        inverse |= fahrenheitRange << 4;
      }
      for (final data in [byte, inverse]) {
        writer.bits(
          data,
          8,
          oneMark: 552,
          oneSpace: 1656,
          zeroMark: 552,
          zeroSpace: 552,
        );
      }
    }
    writer
      ..mark(552)
      ..space(5244);
  }
  if (fahrenheitRange == null) writer.space(100000);
  return writer.finish();
}
