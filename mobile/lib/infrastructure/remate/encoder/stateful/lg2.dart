import 'lg.dart' as lg;
import '../../../../domain/models/remate/protocol_view.dart';
import '../utils/state_resolver.dart';

const supportedStates = <String>{
  ...lg.supportedStates,
  'display',
  'horizontalSwing',
  'verticalSwing',
};

const _verticalCommands = {
  'lowest': 0x8813048,
  'low': 0x8813059,
  'middle': 0x881306a,
  'uppermiddle': 0x881307b,
  'high': 0x881308c,
  'highest': 0x881309d,
  'auto': 0x8813149,
  'off': 0x881315a,
};

List<int> encodeState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
) {
  final target = prepareState(protocol, rawTarget, previous, supportedStates);
  final power = target['power'];
  if (power is! bool) throw ArgumentError.value(power, 'power');
  if (!power) {
    return lg.lgPulses(lg.lgOff, alternateTiming: true);
  }

  final directCommands = <int>[];

  if (_changedBool('display', target, previous, defaultValue: true)) {
    directCommands.add(0x88c00a6);
  }

  final horizontal = target['horizontalSwing'];
  if (horizontal is! bool) {
    throw ArgumentError.value(horizontal, 'horizontalSwing');
  }
  if (_changedBool('horizontalSwing', target, previous, defaultValue: false)) {
    directCommands.add(horizontal ? 0x881316b : 0x881317c);
  }

  final vertical = target['verticalSwing'];
  if (vertical is! String || !_verticalCommands.containsKey(vertical)) {
    throw ArgumentError.value(vertical, 'verticalSwing');
  }
  final previousVertical = previous?['verticalSwing'];
  if (previousVertical == null) {
    if (vertical != 'off') {
      throw ArgumentError(
        'LG2 requires previousState.verticalSwing to resolve swing changes.',
      );
    }
  } else if (previousVertical is! String) {
    throw ArgumentError.value(previousVertical, 'verticalSwing');
  } else if (vertical != previousVertical) {
    directCommands.add(_verticalCommands[vertical]!);
  }

  if (directCommands.isNotEmpty) {
    final pulses = <int>[];
    for (final command in directCommands) {
      pulses.addAll(lg.lgPulses(command, alternateTiming: true));
    }
    return pulses;
  }

  return lg.lgPulses(
    lg.lgState(target, alternateTiming: true),
    alternateTiming: true,
  );
}

bool _changedBool(
  String key,
  Map<String, Object?> target,
  Map<String, Object?>? previous, {
  required bool defaultValue,
}) {
  final value = target[key];
  if (value is! bool) throw ArgumentError.value(value, key);
  final previousValue = previous?[key];
  if (previousValue == null) {
    if (value == defaultValue) return false;
    throw ArgumentError(
      'LG2 requires previousState.$key to resolve action changes.',
    );
  }
  if (previousValue is! bool) {
    throw ArgumentError.value(previousValue, key);
  }
  return value != previousValue;
}
