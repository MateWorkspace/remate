import '../utils/pulse_writer.dart';
import '../utils/state_input.dart';
import '../utils/frame.dart';

// IRremoteESP8266 ir_Hitachi.cpp and ir_Hitachi.h.
const hitachi424States = <String>{
  'power',
  'temperature',
  'mode',
  'fanSpeed',
  'verticalSwing',
};

List<int> encodeHitachi424(
  Map<String, Object?> target,
  Map<String, Object?>? previous, {
  required int bytes,
}) {
  final data = List<int>.filled(bytes, 0);
  data[0] = 1;
  data[1] = 0x10;
  data[3] = 0x40;
  data[5] = 0xFF;
  data[7] = 0xCC;
  data[9] = 0x92;
  data[27] = bytes == 33 ? 0xC1 : 0xE1;
  if (bytes > 33) {
    data[33] = 0x80;
    data[35] = 3;
  }
  if (bytes == 53) {
    data[37] = 1;
    data[39] = 0x88;
    for (final index in [45, 47, 49, 51]) {
      data[index] = 0xFF;
    }
  }

  final power = target.flagBit('power');
  final mode = target.choice('mode', {
    'fan': 1,
    'cool': 3,
    'dry': 5,
    'heat': 6,
  });
  final requestedTemp = target.units('temperature', 16, 32);
  final temp = mode == 1 ? 27 : requestedTemp;
  final requestedFan = target.choice(
    'fanSpeed',
    bytes == 33
        ? {'low': 1, 'medium': 3, 'high': 4, 'auto': 5}
        : {
            'minimum': 1,
            'low': 2,
            'medium': 3,
            'high': 4,
            'auto': 5,
            'maximum': 6,
          },
  );
  var fan = requestedFan;
  if (bytes != 33) {
    if (mode == 5 && fan != 5) fan = fan.clamp(1, 2);
    if (mode == 1 && fan == 5) fan = 1;
    if (fan == 1) data[9] = 0x98;
    if (fan == 6) {
      data[9] = 0xA9;
      data[29] = 0x30;
    }
  }
  field(data, 13, 2, 6, temp);
  data[25] = mode | (fan << 4);
  field(data, 27, 4, 1, power);
  var button = 0x13;
  final previousTemp = previous?['temperature'];
  if (previous?['power'] == target['power'] &&
      previous?['mode'] == target['mode']) {
    if (previous?['fanSpeed'] != null &&
        previous?['fanSpeed'] != target['fanSpeed']) {
      button = 0x42;
    } else if (previousTemp is num && previousTemp != temp) {
      button = temp > previousTemp ? 0x44 : 0x43;
    }
  }
  final swing = target.flagBit('verticalSwing');
  if (bytes == 43) {
    final horizontal = target.choice('horizontalSwing', {
      'auto': 0,
      'leftmost': 5,
      'left': 4,
      'middle': 3,
      'right': 2,
      'rightmost': 1,
    });
    field(data, 35, 0, 3, horizontal);
    field(data, 37, 5, 1, swing);
    final previousHorizontal = previous?['horizontalSwing'] ?? 'middle';
    if (previousHorizontal != target['horizontalSwing']) {
      button = 0x8C;
    }
    if (swing == 1 && previous?['verticalSwing'] != true) {
      button = 0x81;
    }
  } else if (swing == 1 && previous?['verticalSwing'] != true) {
    button = 0x81;
  }
  data[11] = button;
  invertBytePairs(data, 3);
  final writer = PulseWriter();
  if (bytes == 53) {
    writer.mark(29784);
    writer.space(49290);
    appendFrame(
      writer,
      data,
      headerMark: 3416,
      headerSpace: 1604,
      bitMark: 463,
      oneSpace: 1208,
      zeroSpace: 372,
    );
  } else {
    appendFrame(
      writer,
      data,
      headerMark: 3300,
      headerSpace: 1700,
      bitMark: 400,
      oneSpace: 1250,
      zeroSpace: 500,
    );
  }
  return writer.finish();
}
