import '../utils/pulse_writer.dart';
import '../utils/state_input.dart';
import '../utils/frame.dart';
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

// IRremoteESP8266 ir_Tcl.cpp, ir_Tcl.h and ir_Teknopoint.cpp.
const supportedStates = <String>{
  'power',
  'temperature',
  'mode',
  'fanSpeed',
  'verticalSwing',
  'horizontalSwing',
  'quiet',
  'econo',
  'health',
  'turbo',
  'light',
  'onTimer',
  'offTimer',
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  return encodeTclState(target, previous, teknopoint: false);
}

List<int> encodeTclState(
  Map<String, Object?> target,
  Map<String, Object?>? previous, {
  required bool teknopoint,
}) {
  final temperature = target.units('temperature', 16, 31, scale: 2);
  final mode = target.choice('mode', {
    'heat': 1,
    'dry': 2,
    'cool': 3,
    'fan': 7,
    'auto': 8,
  });
  final fan = target.choice('fanSpeed', {
    'auto': 0,
    'quiet': 1,
    'low': 2,
    'medium': 3,
    'high': 5,
  });
  final swing = target.choice('verticalSwing', {
    'off': 0,
    'highest': 1,
    'high': 2,
    'middle': 3,
    'low': 4,
    'lowest': 5,
    'swing': 7,
  });
  final turbo = target.flagBit('turbo');
  final quiet = teknopoint ? 0 : target.flagBit('quiet');
  final onTimer = target.units('onTimer', 0, 720, step: 20) ~/ 20;
  final offTimer = target.units('offTimer', 0, 720, step: 20) ~/ 20;
  final data = <int>[0x23, 0xCB, 0x26, 1, 0, 0x24, 3, 7, 0x40, 0, 0, 0, 0, 0];
  field(data, 5, 2, 1, target.flagBit('power'));
  field(data, 5, 3, 1, offTimer > 0 ? 1 : 0);
  field(data, 5, 4, 1, onTimer > 0 ? 1 : 0);
  field(data, 5, 6, 1, 1 - target.flagBit('light'));
  field(data, 5, 7, 1, target.flagBit('econo'));
  field(data, 6, 0, 4, mode);
  field(data, 6, 4, 1, target.flagBit('health'));
  field(data, 6, 5, 1, turbo);
  field(data, 7, 0, 4, 31 - temperature ~/ 2);
  field(data, 8, 0, 3, turbo == 1 ? 5 : fan);
  field(data, 8, 3, 3, turbo == 1 ? 7 : swing);
  field(data, 8, 6, 1, onTimer + offTimer > 0 ? 1 : 0);
  field(data, 9, 1, 6, offTimer);
  field(data, 10, 1, 6, onTimer);
  field(data, 12, 3, 1, target.flagBit('horizontalSwing'));
  field(data, 12, 5, 1, temperature & 1);
  field(data, 12, 7, 1, teknopoint ? 0 : 1);
  data[13] = byteSum(data.take(13));

  final writer = PulseWriter();
  if (!teknopoint && (previous?['quiet'] != null || quiet == 1)) {
    final previousQuiet = (previous ?? const {}).flagBit('quiet');
    if (quiet != previousQuiet) {
      final special = <int>[
        0x23,
        0xCB,
        0x26,
        2,
        0,
        0x40 | (quiet << 5),
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
      ];
      special[13] = (byteSum(special.take(13)) + 0xF) & 0xFF;
      appendFrame(
        writer,
        special,
        headerMark: 3000,
        headerSpace: 1650,
        bitMark: 500,
        oneSpace: 1050,
        zeroSpace: 325,
      );
    }
  }
  appendFrame(
    writer,
    data,
    headerMark: teknopoint ? 3600 : 3000,
    headerSpace: teknopoint ? 1600 : 1650,
    bitMark: teknopoint ? 477 : 500,
    oneSpace: teknopoint ? 1200 : 1050,
    zeroSpace: teknopoint ? 530 : 325,
  );
  return writer.finish();
}
