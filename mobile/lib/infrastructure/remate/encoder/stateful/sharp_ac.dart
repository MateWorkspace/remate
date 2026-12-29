import '../utils/pulse_writer.dart';
import '../utils/state_input.dart';
import '../utils/frame.dart';
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

// IRremoteESP8266 ir_Sharp.cpp and ir_Sharp.h, using reset profile A907.
const supportedStates = <String>{
  'power',
  'temperature',
  'mode',
  'fanSpeed',
  'verticalSwing',
  'clean',
  'ion',
  'turbo',
  'timerEnabled',
  'timer',
  'timerType',
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  final mode = target.choice('mode', {
    'auto': 0,
    'fan': 0,
    'heat': 1,
    'cool': 2,
    'dry': 3,
  });
  if (target['mode'] == 'fan') {
    throw UnsupportedError(
      'SHARP_AC fan mode requires a remote profile other than A907',
    );
  }
  final temp = target.units('temperature', 15, 30);
  final fan = target.choice('fanSpeed', {
    'auto': 2,
    'low': 4,
    'medium': 3,
    'high': 5,
  }, fallback: 0);
  final power = target.flagBit('power');
  final clean = target.flagBit('clean');
  final turbo = target.flagBit('turbo');
  final timerEnabled = target.flagBit('timerEnabled');
  final halfHours = target.units('timer', 0, 720, step: 30) ~/ 30;
  final timerType = target.choice('timerType', {'Off': 0, 'On': 1});
  if (clean == 1 && turbo == 1) {
    throw ArgumentError(
      'The Sharp clean and turbo actions are mutually exclusive',
    );
  }
  if (timerEnabled == 1 && halfHours == 0) {
    throw ArgumentError.value(
      target['timer'],
      'timer',
      'An enabled timer requires a duration',
    );
  }
  var swing = target.choice('verticalSwing', {
    'no change': 0,
    'high': 1,
    'off': 2,
    'middle': 3,
    'low': 4,
    'last': 5,
    'lowest': 6,
    'coanda': 6,
    'toggle': 7,
  });
  if (swing == 6 && mode != 1) swing = 4;
  if (swing == 7 && previous?['verticalSwing'] == 'toggle') swing = 0;
  final data = <int>[0xAA, 0x5A, 0xCF, 0x10, 0, 1, 0, 0, 8, 0x80, 0, 0xE0, 1];
  final onCode = previous?['power'] == false ? 1 : 3;
  final normalMode = mode == 0 || mode == 3;
  data[4] = normalMode ? 0 : 0xC0 | (temp - 15);
  field(data, 5, 4, 4, power == 0 ? 2 : onCode);
  field(data, 6, 0, 2, mode);
  field(
    data,
    6,
    4,
    3,
    normalMode && (mode == 3 || target['fanSpeed'] != null) ? 2 : fan,
  );
  field(data, 8, 0, 3, swing);
  field(data, 11, 2, 1, target.flagBit('ion'));
  if (power == 1 && previous?['power'] != false) {
    if (swing != 0 || target['ion'] == true) {
      data[10] = 6;
    } else if (target['temperature'] != previous?['temperature'] &&
        !normalMode) {
      data[10] = 4;
    } else if (target['fanSpeed'] != previous?['fanSpeed'] &&
        target['fanSpeed'] != null) {
      data[10] = 5;
    }
  }
  final writer = PulseWriter();
  if (clean == 1) {
    if (previous?['power'] != false) {
      final off = List<int>.of(data);
      field(off, 5, 4, 4, 2);
      off[10] = 0;
      _append(writer, off);
    }
    field(data, 5, 4, 4, 1);
    field(data, 6, 0, 2, 3);
    field(data, 6, 3, 1, 1);
    field(data, 6, 4, 3, 2);
    data[4] = 0;
    data[10] = 0;
  }
  _append(writer, data);
  if (power == 1 && (turbo == 1 || previous?['turbo'] == true)) {
    final action = List<int>.of(data);
    field(action, 5, 4, 4, turbo == 1 ? 6 : 7);
    if (turbo == 1) field(action, 6, 4, 3, 7);
    action[10] = 1;
    _append(writer, action);
  }
  if (timerEnabled == 1 || previous?['timerEnabled'] == true) {
    final action = List<int>.of(data);
    field(action, 5, 4, 4, 8);
    action[7] = timerEnabled == 1
        ? 0x80 | (timerType << 6) | (halfHours ~/ 2)
        : 0;
    action[10] = timerEnabled == 1 && halfHours.isOdd ? 0xDE : 0xC0;
    _append(writer, action);
  }
  return writer.finish();
}

void _append(PulseWriter writer, List<int> data) {
  var xor = data[12] & 0xF;
  for (final byte in data.take(12)) {
    xor ^= byte;
  }
  field(data, 12, 4, 4, xor ^ (xor >> 4));
  appendFrame(
    writer,
    data,
    headerMark: 3800,
    headerSpace: 1900,
    bitMark: 470,
    oneSpace: 1400,
    zeroSpace: 500,
  );
}
