import '../utils/pulse_writer.dart';
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

const supportedStates = <String>{'power', 'temperature', 'mode', 'fanSpeed'};

const lgModes = {'cool': 0, 'dry': 1, 'fan': 2, 'auto': 3, 'heat': 4};
const lgFans = {'lowest': 0, 'low': 1, 'medium': 2, 'maximum': 4, 'auto': 5};
const lgOff = 0x88c0051;

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  return lgPulses(lgState(target), alternateTiming: false);
}

int lgState(Map<String, Object?> state, {bool alternateTiming = false}) {
  final power = state['power'];
  if (power is! bool) throw ArgumentError.value(power, 'power');
  if (!power) return lgOff;

  final temperature = state['temperature'];
  if (temperature is! int || temperature < 16 || temperature > 30) {
    throw ArgumentError.value(temperature, 'temperature', 'Expected 16–30 °C');
  }
  final mode = lgModes[state['mode']];
  if (mode == null) throw ArgumentError.value(state['mode'], 'mode');

  final fanSpeed = state['fanSpeed'];
  if (alternateTiming && (fanSpeed == 'low' || fanSpeed == 'high')) {
    throw UnsupportedError('LG2 $fanSpeed fan requires a remote model');
  }
  final fan = lgFans[fanSpeed];
  if (fan == null) throw ArgumentError.value(fanSpeed, 'fanSpeed');

  final command = (mode << 8) | ((temperature - 15) << 4) | fan;
  return (0x88 << 20) |
      (command << 4) |
      ((mode + temperature - 15 + fan) & 0xf);
}

// IRremoteESP8266 ir_LG.cpp, sendLG and sendLG2.
List<int> lgPulses(int raw, {required bool alternateTiming}) {
  final leaderMark = alternateTiming ? 3200 : 8500;
  final leaderSpace = alternateTiming ? 9900 : 4250;
  final bitMark = alternateTiming ? 480 : 550;
  var elapsed = leaderMark + leaderSpace + bitMark;
  for (var bit = 0; bit < 28; bit++) {
    elapsed += bitMark + ((raw & (1 << bit)) == 0 ? 550 : 1600);
  }
  final writer = PulseWriter()
    ..mark(leaderMark)
    ..space(leaderSpace)
    ..bits(
      raw,
      28,
      oneMark: bitMark,
      oneSpace: 1600,
      zeroMark: bitMark,
      zeroSpace: 550,
    )
    ..mark(bitMark)
    ..space((108050 - elapsed).clamp(39750, 108050));
  return writer.finish();
}
