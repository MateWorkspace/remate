import '../utils/pulse_writer.dart';
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

const supportedStates = <String>{
  'power',
  'mode',
  'temperature',
  'fanSpeed',
  'swing',
  'filter',
  'econo',
  'turbo',
};

const _swingValues = {'step': 0, 'on': 1, 'off': 2, 'toggle': 4};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  final power = _flag(target, 'power');
  final filter = _flag(target, 'filter');
  final econo = _flag(target, 'econo');
  final turbo = _flag(target, 'turbo');
  if ((turbo && econo) || (filter && (econo || turbo))) {
    throw ArgumentError(
      'TOSHIBA_AC filter, econo and turbo are mutually exclusive',
    );
  }
  if (!power && (econo || turbo)) {
    throw ArgumentError('TOSHIBA_AC econo and turbo require power on');
  }

  final mode = const {
    'auto': 0,
    'cool': 1,
    'dry': 2,
    'heat': 3,
    'fan': 4,
  }[target['mode']];
  final fan = const {
    'auto': 0,
    'minimum': 2,
    'low': 3,
    'medium': 4,
    'high': 5,
    'maximum': 6,
  }[target['fanSpeed']];
  final swingValue = target['swing'];
  final temperature = target['temperature'];
  if (mode == null) throw ArgumentError.value(target['mode'], 'mode');
  if (fan == null) throw ArgumentError.value(target['fanSpeed'], 'fanSpeed');
  if (swingValue is! String) {
    throw ArgumentError.value(swingValue, 'swing');
  }
  final swing = _swingValues[swingValue];
  if (swing == null) throw ArgumentError.value(swingValue, 'swing');
  if (temperature is! int || temperature < 17 || temperature > 30) {
    throw ArgumentError.value(temperature, 'temperature', 'Expected 17-30 °C');
  }

  if (_swingChanged(swingValue, previous)) {
    final writer = PulseWriter();
    _swing(writer, swing);
    return writer.finish();
  }

  final writer = PulseWriter();
  final length = econo || turbo ? 4 : 3;
  _frame(writer, [
    0xf2,
    0x0d,
    length,
    length ^ 0xff,
    length == 4 ? 0x09 : 0x01,
    (temperature - 17) << 4,
    (fan << 5) | (power ? mode : 7),
    filter ? 0x10 : 0,
    if (length == 4) (econo ? 3 : 1),
  ]);
  return writer.finish();
}

bool _swingChanged(String swing, Map<String, Object?>? previous) {
  final previousSwing = previous?['swing'];
  if (previousSwing == null) {
    if (swing == 'off') return false;
    throw ArgumentError(
      'TOSHIBA_AC requires previousState.swing to resolve swing changes.',
    );
  }
  if (previousSwing is! String) {
    throw ArgumentError.value(previousSwing, 'swing');
  }
  return swing != previousSwing;
}

bool _flag(Map<String, Object?> target, String name) {
  final value = target[name];
  if (value is! bool) throw ArgumentError.value(value, name);
  return value;
}

void _swing(PulseWriter writer, int swing) {
  _frame(writer, [0xf2, 0x0d, 0x01, 0xfe, 0x21, swing]);
}

// IRToshibaAC::send uses one additional copy per frame.
void _frame(PulseWriter writer, List<int> data) {
  final checksum = data.fold(0, (int xor, int byte) => xor ^ byte);
  final bytes = [...data, checksum];
  for (var copy = 0; copy < 2; copy++) {
    writer
      ..mark(4400)
      ..space(4300);
    for (final byte in bytes) {
      writer.bits(
        byte,
        8,
        oneMark: 580,
        oneSpace: 1600,
        zeroMark: 580,
        zeroSpace: 490,
      );
    }
    writer
      ..mark(580)
      ..space(7400);
  }
}
