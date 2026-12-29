import '../utils/pulse_writer.dart';
import '../utils/state_input.dart';
import '../utils/frame.dart';
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

// IRremoteESP8266 ir_Mitsubishi.cpp and ir_Mitsubishi.h.
const supportedStates = <String>{
  'power',
  'temperature',
  'mode',
  'fanSpeed',
  'verticalSwing',
  'horizontalSwing',
  'clock',
  'onTimer',
  'offTimer',
  'timerMode',
  'weeklyTimer',
  'iSee',
  'econo',
  'absenceDetection',
  'heat10C',
  'naturalFlow',
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  final data = <int>[
    0x23,
    0xCB,
    0x26,
    1,
    0,
    0x20,
    8,
    6,
    0x30,
    0x45,
    0x67,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
  ];
  final heat10 = target.flagBit('heat10C');
  final temperature = target.units('temperature', 16, 31, scale: 2);
  final mode = target.choice('mode', {
    'auto': 4,
    'cool': 3,
    'dry': 2,
    'fan': 7,
    'heat': 1,
  });
  final fan = target.choice('fanSpeed', {
    'auto': 0,
    '1': 1,
    '2': 2,
    '3': 3,
    '4': 4,
    'quiet': 5,
  });
  field(data, 5, 5, 1, target.flagBit('power'));
  field(data, 6, 3, 3, heat10 == 1 ? 1 : mode);
  field(data, 6, 6, 1, target.flagBit('iSee'));
  data[7] = heat10 == 1
      ? 0
      : (temperature ~/ 2 - 16) | ((temperature & 1) << 4);
  data[8] = heat10 == 1 ? 0 : (const {3: 6, 2: 2, 7: 7}[mode] ?? 0);
  field(
    data,
    8,
    4,
    4,
    target.choice('horizontalSwing', {
      'leftmost': 1,
      'left': 2,
      'middle': 3,
      'right': 4,
      'rightmost': 5,
      'wide': 6,
      'auto': 8,
    }),
  );
  field(data, 9, 0, 3, fan);
  field(
    data,
    9,
    3,
    3,
    target.choice('verticalSwing', {
      'auto': 0,
      '1': 1,
      '2': 2,
      '3': 3,
      '4': 4,
      '5': 5,
      '6': 6,
      'swing': 7,
    }),
  );
  field(data, 9, 7, 1, fan == 0 ? 1 : 0);
  data[10] = target.units('clock', 0, 1430, step: 10) ~/ 10;
  data[11] = target.units('offTimer', 0, 1430, step: 10) ~/ 10;
  data[12] = target.units('onTimer', 0, 1430, step: 10) ~/ 10;
  field(
    data,
    13,
    0,
    3,
    target.choice('timerMode', {
      'Off': 0,
      'On timer': 5,
      'Off timer': 3,
      'On and off timers': 7,
    }),
  );
  field(data, 13, 3, 1, target.flagBit('weeklyTimer'));
  field(data, 14, 5, 1, target.flagBit('econo'));
  field(data, 15, 2, 1, target.flagBit('absenceDetection'));
  field(data, 15, 5, 1, heat10);
  field(data, 16, 1, 1, target.flagBit('naturalFlow'));
  data[17] = byteSum(data.take(17));
  final writer = PulseWriter();
  for (var frame = 0; frame < 2; frame++) {
    appendFrame(
      writer,
      data,
      headerMark: 3400,
      headerSpace: 1750,
      bitMark: 450,
      oneSpace: 1300,
      zeroSpace: 420,
      footerMark: 440,
      gap: 15500,
    );
  }
  return writer.finish();
}
