import 'dart:convert';

import '../../../../domain/models/remate/protocol_view.dart';

Map<String, Object?> prepareState(
  ProtocolView protocol,
  Map<String, Object?> rawTarget,
  Map<String, Object?>? previous,
  Set<String> supportedStates, {
  bool Function(String key, Map<String, Object?> target)? usePrevious,
}) {
  final protocolCode = protocol.protocol.code;
  for (final key in rawTarget.keys) {
    if (!supportedStates.contains(key)) {
      throw UnsupportedError(
        '$protocolCode cannot encode state $key from the documented input.',
      );
    }
  }

  final entries = {
    for (final entry in protocol.states) entry.state.code: entry,
  };
  final effective = <String, Object?>{};
  for (final key in supportedStates) {
    final entry = entries[key];
    if (entry == null) {
      throw StateError('Protocol view $protocolCode is missing state "$key".');
    }
    final rawDefault = entry.protocolState.defaultValue;
    final defaultValue = rawDefault == null ? null : jsonDecode(rawDefault);
    if (key == 'power' &&
        defaultValue == null &&
        !rawTarget.containsKey(key) &&
        rawTarget['powerToggle'] == true) {
      continue;
    }
    var value = defaultValue;
    if (rawTarget.containsKey(key)) {
      value = rawTarget[key];
    } else if (key == 'powerToggle' || key == 'buttonReleased') {
      value = _inactiveAction(entry, defaultValue);
    } else if (usePrevious?.call(key, rawTarget) ?? true) {
      value = previous?[key] ?? value;
    }
    if (value != null) {
      effective[key] = _normalizeNumber(value);
    }
  }
  return effective;
}

Object? _inactiveAction(ProtocolStateEntry entry, Object? defaultValue) {
  final options = jsonDecode(entry.protocolState.options);
  final type = switch (defaultValue) {
    bool _ => 'boolean',
    num _ => 'number',
    String _ => 'options',
    _ => entry.state.type,
  };
  return type == 'boolean' && options is List && options.isEmpty
      ? false
      : defaultValue;
}

Object _normalizeNumber(Object value) =>
    value is double && value.isFinite && value == value.truncateToDouble()
    ? value.toInt()
    : value;
