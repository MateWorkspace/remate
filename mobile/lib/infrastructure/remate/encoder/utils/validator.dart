import 'dart:convert';

import '../../../../domain/models/remate/protocol_view.dart';

List<int> validateWaveform(List<int> pulses) {
  if (pulses.isEmpty || pulses.any((duration) => duration <= 0)) {
    throw StateError('The encoder returned an invalid waveform.');
  }
  return pulses;
}

void validateStatelessButton(ProtocolView view, String button) {
  if (view.protocol.statefulness != 'stateless') {
    throw ArgumentError.value(
      view.protocol.code,
      'protocol',
      'Expected a stateless protocol',
    );
  }
  final documented = view.buttons.any((entry) => entry.button.code == button);
  if (!documented) {
    throw ArgumentError.value(
      button,
      'button',
      'Unknown button for ${view.protocol.code}',
    );
  }
}

void validateStateful(
  ProtocolView view,
  Map<String, Object?> targetState,
  Map<String, Object?>? previousState,
) {
  if (view.protocol.statefulness != 'stateful') {
    throw ArgumentError.value(
      view.protocol.code,
      'protocol',
      'Expected a stateful protocol',
    );
  }

  final entries = {for (final entry in view.states) entry.state.code: entry};

  Object? decodeDefault(String? raw) => raw == null ? null : jsonDecode(raw);

  List<Object> decodeOptions(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      throw FormatException('Expected a JSON array of options: $raw');
    }
    return decoded.cast<Object>();
  }

  void validateValue(String key, Object? value, ProtocolStateEntry entry) {
    final options = decodeOptions(entry.protocolState.options);
    if (options.isNotEmpty) {
      if (!options.contains(value)) {
        throw ArgumentError.value(value, key, 'Expected one of $options');
      }
      return;
    }
    final defaultValue = decodeDefault(entry.protocolState.defaultValue);
    final type = switch (defaultValue) {
      bool _ => 'boolean',
      num _ => 'number',
      String _ => 'options',
      _ => entry.state.type,
    };
    final validType = switch (type) {
      'boolean' => value is bool,
      'number' => value is num && value.isFinite,
      'options' => value is String,
      _ => false,
    };
    if (!validType) {
      throw ArgumentError.value(value, key, 'Expected a $type');
    }
    if (value is! num) return;
    final minimum = entry.protocolState.minimum;
    final maximum = entry.protocolState.maximum;
    if ((minimum != null && value < minimum) ||
        (maximum != null && value > maximum)) {
      throw ArgumentError.value(
        value,
        key,
        'Outside the range $minimum-$maximum',
      );
    }
    final step = entry.protocolState.step;
    if (step != null) {
      final units = (value - (minimum ?? 0)) / step;
      if ((units - units.round()).abs() > 1e-8) {
        throw ArgumentError.value(value, key, 'Expected a step of $step');
      }
    }
  }

  for (final entry in targetState.entries) {
    final state = entries[entry.key];
    if (state == null) {
      throw ArgumentError.value(entry.key, 'targetState', 'Unknown key');
    }
    validateValue(entry.key, entry.value, state);
  }

  if (previousState != null) {
    for (final entry in previousState.entries) {
      final state = entries[entry.key];
      if (state == null) {
        throw ArgumentError.value(entry.key, 'previousState', 'Unknown key');
      }
      if (entry.value != null) {
        validateValue(entry.key, entry.value, state);
      }
    }
  }
}
