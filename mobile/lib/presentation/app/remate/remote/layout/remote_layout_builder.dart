import 'dart:convert';

import 'package:flutter/material.dart';

import '../../../../../domain/models/remate/protocol_view.dart';
import 'remote_layout.dart';
import 'remote_layout_profiles.dart';

RemoteLayoutSpec buildRemoteLayout(
  ProtocolView view,
  Map<String, Object?> state,
) {
  final profile = remoteLayoutProfiles[view.protocol.code];
  if (view.protocol.statefulness == 'stateful') {
    return _buildStateful(client: view, state: state, profile: profile);
  }
  return _buildStateless(view: view, profile: profile);
}

const _powerKeys = {'power', 'powerToggle'};
const _climateKeys = {'temperature', 'mode', 'temperatureUnit'};
const _fanSwingKeys = {
  'fanSpeed',
  'verticalSwing',
  'verticalSwingToggle',
  'horizontalSwing',
  'horizontalSwingToggle',
  'swing',
  'swingAuto',
  'swingToggle',
  'threeDimensionalSwing',
  'vanePosition',
};

bool _isTimerKey(String key) =>
    key.toLowerCase().contains('timer') ||
    key == 'clock' ||
    key == 'currentDay';

bool _isActionState(String key) =>
    key.endsWith('Toggle') ||
    key == 'pressToggle' ||
    key == 'buttonReleased' ||
    key == 'sensorUpdate';

Object? _decodeScalar(String? raw) {
  if (raw == null) return null;
  try {
    final decoded = jsonDecode(raw);
    if (decoded is num) return decoded;
  } catch (_) {
    // Ignore malformed defaults.
  }
  return null;
}

List<Object?> _decodeOptions(String raw) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is List) return decoded.cast<Object?>();
  } catch (_) {
    // Invalid options are treated as an empty option set.
  }
  return const [];
}

RemoteLayoutSpec _buildStateful({
  required ProtocolView client,
  required Map<String, Object?> state,
  required RemoteLayoutProfile? profile,
}) {
  final power = <RemoteControlSpec>[];
  final climate = <RemoteControlSpec>[];
  final fanSwing = <RemoteControlSpec>[];
  final timers = <RemoteControlSpec>[];
  final extras = <RemoteControlSpec>[];

  for (final entry in client.states) {
    final code = entry.state.code;
    final spec = _stateControl(entry, state[code]);
    if (_powerKeys.contains(code)) {
      power.add(spec);
    } else if (_climateKeys.contains(code)) {
      climate.add(spec);
    } else if (_fanSwingKeys.contains(code)) {
      fanSwing.add(spec);
    } else if (_isTimerKey(code)) {
      timers.add(spec);
    } else {
      extras.add(spec);
    }
  }

  return _assemble(profile, [
    RemoteSectionSpec(title: 'Power', controls: power, primary: true),
    RemoteSectionSpec(title: 'Climate', controls: climate),
    RemoteSectionSpec(title: 'Fan & swing', controls: fanSwing),
    RemoteSectionSpec(title: 'Timers', controls: timers),
    RemoteSectionSpec(title: 'Controls', controls: extras),
  ]);
}

RemoteControlSpec _stateControl(ProtocolStateEntry entry, Object? value) {
  final code = entry.state.code;
  final label = entry.state.name;
  final type = entry.state.type;
  final options = _decodeOptions(entry.protocolState.options);
  if (_isActionState(code)) {
    return RemoteControlSpec(
      kind: RemoteControlKind.stateAction,
      key: code,
      label: label,
    );
  }
  if (type == 'boolean') {
    return RemoteControlSpec(
      kind: code == 'power'
          ? RemoteControlKind.power
          : RemoteControlKind.stateToggle,
      key: code,
      label: label,
      value: value is bool ? value : false,
    );
  }
  if (type == 'options' || options.isNotEmpty) {
    return RemoteControlSpec(
      kind: RemoteControlKind.stateOptions,
      key: code,
      label: label,
      value: value ?? options.firstOrNull,
      options: options,
    );
  }
  return RemoteControlSpec(
    kind: RemoteControlKind.stateNumber,
    key: code,
    label: label,
    value: value is num
        ? value
        : _decodeScalar(entry.protocolState.defaultValue),
    minimum: entry.protocolState.minimum,
    maximum: entry.protocolState.maximum,
    step: entry.protocolState.step,
    unit: entry.protocolState.unit,
  );
}

const _statelessPowerKeys = {'power', 'powerOn', 'powerOff', 'powerToggle'};
const _statelessNavigationKeys = {
  'automaticUp',
  'automaticDown',
  'left',
  'ok',
  'source',
  'volumeUp',
  'switchChannel',
  'stop',
  'mute',
  'digit0',
  'digit1AndOk',
};
const _statelessColorKeys = {
  'red',
  'green',
  'blue',
  'yellow',
  'white',
  'orange',
  'pink',
  'pinkRed',
  'midBlue',
  'rainbow',
  'lightGreen',
};

RemoteLayoutSpec _buildStateless({
  required ProtocolView view,
  required RemoteLayoutProfile? profile,
}) {
  final power = <RemoteControlSpec>[];
  final navigation = <RemoteControlSpec>[];
  final colors = <RemoteControlSpec>[];
  final lights = <RemoteControlSpec>[];
  final timers = <RemoteControlSpec>[];
  final extras = <RemoteControlSpec>[];

  for (final entry in view.buttons) {
    final code = entry.button.code;
    final spec = RemoteControlSpec(
      kind: RemoteControlKind.button,
      key: code,
      label: entry.button.name,
    );
    if (_statelessPowerKeys.contains(code)) {
      power.add(spec);
    } else if (_statelessNavigationKeys.contains(code)) {
      navigation.add(spec);
    } else if (_statelessColorKeys.contains(code)) {
      colors.add(spec);
    } else if (code.toLowerCase().contains('light')) {
      lights.add(spec);
    } else if (code.toLowerCase().contains('timer')) {
      timers.add(spec);
    } else {
      extras.add(spec);
    }
  }

  return _assemble(profile, [
    RemoteSectionSpec(title: 'Power', controls: power, primary: true),
    RemoteSectionSpec(title: 'Navigation', controls: navigation),
    RemoteSectionSpec(title: 'Colors', controls: colors),
    RemoteSectionSpec(title: 'Light', controls: lights),
    RemoteSectionSpec(title: 'Timers', controls: timers),
    RemoteSectionSpec(title: 'Buttons', controls: extras),
  ]);
}

RemoteLayoutSpec _assemble(
  RemoteLayoutProfile? profile,
  List<RemoteSectionSpec> sections,
) {
  final nonEmpty = sections
      .where((section) => section.controls.isNotEmpty)
      .toList();
  final order = profile?.controlOrder ?? const <String>[];
  if (order.isNotEmpty) {
    int rank(RemoteControlSpec control) {
      final index = order.indexOf(control.key);
      return index < 0 ? order.length : index;
    }

    for (final section in nonEmpty) {
      final sorted = [...section.controls];
      sorted.sort((a, b) => rank(a).compareTo(rank(b)));
      final index = nonEmpty.indexOf(section);
      nonEmpty[index] = RemoteSectionSpec(
        title: section.title,
        controls: sorted,
        primary: section.primary,
      );
    }
  }
  final sectionOrder = profile?.sectionOrder ?? const <String>[];
  if (sectionOrder.isNotEmpty) {
    nonEmpty.sort((a, b) {
      final ai = sectionOrder.indexOf(a.title);
      final bi = sectionOrder.indexOf(b.title);
      return (ai < 0 ? sectionOrder.length : ai).compareTo(
        bi < 0 ? sectionOrder.length : bi,
      );
    });
  }
  return RemoteLayoutSpec(sections: List.unmodifiable(nonEmpty));
}

IconData remoteIconFor(String code) {
  final lower = code.toLowerCase();
  if (lower.contains('power')) return Icons.power_settings_new;
  if (lower.contains('temperature')) return Icons.thermostat;
  if (lower.contains('fan')) return Icons.air;
  if (lower.contains('swing') || lower.contains('vane')) {
    return Icons.swap_vert;
  }
  if (lower.contains('mode')) return Icons.tune;
  if (lower.contains('timer') || lower.contains('clock')) return Icons.timer;
  if (lower.contains('light')) return Icons.lightbulb_outline;
  if (lower.contains('sleep') || lower.contains('night')) {
    return Icons.bedtime_outlined;
  }
  if (lower.contains('quiet') || lower.contains('mute')) {
    return Icons.volume_off_outlined;
  }
  if (lower.contains('clean')) return Icons.cleaning_services_outlined;
  if (lower.contains('turbo') || lower.contains('powerful')) return Icons.bolt;
  if (lower.contains('eco') || lower.contains('econo')) {
    return Icons.eco_outlined;
  }
  if (lower.contains('ion')) return Icons.blur_on;
  if (lower.contains('ok')) return Icons.check;
  if (lower.contains('up')) return Icons.keyboard_arrow_up;
  if (lower.contains('down')) return Icons.keyboard_arrow_down;
  if (lower.contains('left')) return Icons.chevron_left;
  if (lower.contains('volume')) return Icons.volume_up;
  if (lower.contains('channel')) return Icons.tv;
  if (lower.contains('source')) return Icons.input;
  return Icons.radio_button_unchecked;
}
