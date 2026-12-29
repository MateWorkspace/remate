import 'haier_common.dart';
import '../utils/state_input.dart';
import '../utils/frame.dart';

// IRremoteESP8266 ir_Haier.cpp and ir_Haier.h.
const haierLongStates = <String>{
  'power',
  'temperature',
  'mode',
  'fanSpeed',
  'health',
  'turbo',
  'quiet',
  'sleep',
  'lock',
  'temperatureUnit',
  'onTimer',
  'offTimer',
  'timerMode',
  'verticalSwing',
};

List<int> encodeHaierLong(
  Map<String, Object?> target,
  Map<String, Object?>? previous, {
  required int bytes,
}) {
  final model160 = bytes == 20;
  final data = List<int>.filled(bytes, 0);
  final fahrenheit = target.choice('temperatureUnit', {
    'Celsius': 0,
    'Fahrenheit': 1,
  });
  final temp = fahrenheit == 1
      ? target.units('temperature', 60, 86)
      : target.units('temperature', 16, 30);
  final nativeFahrenheit = temp + (temp >= 77 ? 1 : 0) + (temp >= 79 ? 1 : 0);
  final mode = target.choice('mode', {
    'auto': 0,
    'cool': 1,
    'dry': 2,
    'heat': 4,
    'fan': 6,
  });
  final fan = target.choice('fanSpeed', {
    'auto': 5,
    'low': 3,
    'medium': 2,
    'high': 1,
  });
  var swing = target.choice(
    'verticalSwing',
    model160
        ? {
            'off': 0,
            'top': 1,
            'highest': 2,
            'high': 4,
            'middle': 6,
            'low': 8,
            'lowest': 3,
            'auto': 12,
          }
        : {
            'off': 0,
            'top': 1,
            'middle': 2,
            'bottom': 3,
            'down': 10,
            'auto': 12,
          },
  );
  if (!model160 && swing == 2 && mode == 4) swing = 3;
  if (!model160 && swing == 3 && mode != 4) swing = 2;
  final horizontal = model160
      ? 0
      : target.choice('horizontalSwing', {
          'leftmost': 3,
          'left': 4,
          'middle': 0,
          'right': 5,
          'rightmost': 6,
          'auto': 7,
        });
  final on = target.units('onTimer', 0, 1439);
  final off = target.units('offTimer', 0, 1439);
  var timer = target.choice('timerMode', {
    'Off': 0,
    'Off timer': 1,
    'On timer': 2,
    'On then off': 4,
    'Off then on': 5,
  });
  final turningTimersOff =
      timer == 0 &&
      previous?['timerMode'] != null &&
      previous?['timerMode'] != 'Off';
  if (timer == 0 && !turningTimersOff) {
    if (on > 0) {
      timer = off > 0 ? 4 : 2;
    } else if (off > 0) {
      timer = 1;
    }
  }
  if (timer == 1 && off == 0 ||
      timer == 2 && on == 0 ||
      timer >= 4 && (on == 0 || off == 0)) {
    throw ArgumentError(
      'The selected Haier timer mode requires active timer values',
    );
  }

  final turbo = target.flagBit('turbo');
  final quiet = target.flagBit('quiet');
  if (turbo + quiet > 1 || turbo + quiet > 0 && mode != 1 && mode != 4) {
    throw ArgumentError(
      'Haier permits turbo or quiet independently in cool and heat modes',
    );
  }
  final power = target.flagBit('power');
  final light = model160 ? target.flagBit('lightToggle') : 0;
  final clean = model160 ? target.flagBit('clean') : 0;
  final aux = model160 ? target.flagBit('auxiliaryHeating') : 0;

  var button = 5;
  if (light == 1) {
    button = 21;
  } else if (power == 1 && previous?['power'] != false) {
    if (changed(target, previous, 'mode', 'auto')) {
      button = 6;
    } else if (changed(target, previous, 'temperatureUnit', 'Celsius')) {
      button = 26;
    } else if (changed(target, previous, 'timerMode', 'Off') ||
        changed(target, previous, 'onTimer', 0) ||
        changed(target, previous, 'offTimer', 0)) {
      button = 16;
    } else if (model160 && changed(target, previous, 'clean', false)) {
      button = 25;
    } else if (model160 &&
        changed(target, previous, 'auxiliaryHeating', false)) {
      button = 22;
    } else if (changed(target, previous, 'lock', false)) {
      button = 20;
    } else if (changed(target, previous, 'verticalSwing', 'off')) {
      button = 2;
    } else if (!model160 &&
        changed(target, previous, 'horizontalSwing', 'middle')) {
      button = 3;
    } else if (changed(target, previous, 'health', !model160)) {
      button = 7;
    } else if (changed(target, previous, 'turbo', false) ||
        changed(target, previous, 'quiet', false)) {
      button = 8;
    } else if (changed(target, previous, 'sleep', false)) {
      button = 11;
    } else if (changed(target, previous, 'fanSpeed', 'auto')) {
      button = 4;
    } else if (previous?['temperature'] case final num old when old != temp) {
      button = temp > old ? 0 : 1;
    }
  }
  final onMins = timer == 0 || timer == 1 ? 0 : on;
  final offMins = timer == 0 || timer == 2 ? 0 : off;
  data[0] = 0xA6;
  data[1] =
      ((fahrenheit == 1 ? (nativeFahrenheit - 60) ~/ 2 : temp - 16) << 4) |
      swing;
  data[2] = horizontal << 5;
  data[3] = (timer << 5) | (target.flagBit('health') << 1);
  data[4] = (power << 6) | (aux << 7);
  data[5] = (fan << 5) | (offMins ~/ 60);
  data[6] = (quiet << 7) | (turbo << 6) | (offMins % 60);
  data[7] = (mode << 5) | (onMins ~/ 60);
  data[8] = (target.flagBit('sleep') << 7) | (onMins % 60);
  data[10] =
      (fahrenheit << 5) |
      (clean << 4) |
      (fahrenheit == 1 ? nativeFahrenheit & 1 : 0);
  data[12] = (target.flagBit('lock') << 5) | button;
  data[13] = byteSum(data.take(13));
  if (bytes > 14) {
    data[14] = model160 ? 0xB5 : 0xB7;
    data[15] = clean << 6;
    data[16] = (fan == 5 ? 0 : fan) << (model160 ? 5 : 6);
    data[bytes - 1] = byteSum(data.skip(14).take(bytes - 15));
  }
  return emitHaier(data);
}
