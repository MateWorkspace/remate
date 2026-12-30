import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../../application/remate/catalog/usecase.dart';
import '../../../../application/remate/device/usecase.dart';
import '../../../../domain/models/remate/protocol_view.dart';

final class RemoteController extends ChangeNotifier {
  RemoteController({required this.catalog, required this.device});

  final CatalogUsecase catalog;
  final DeviceUsecase device;

  ProtocolView? _protocol;
  final Map<String, Object?> _state = {};
  bool _loading = false;
  bool _sending = false;
  String? _error;
  String? _selectedLabel;
  bool _disposed = false;

  ProtocolView? get protocol => _protocol;
  Map<String, Object?> get state => Map.unmodifiable(_state);
  bool get loading => _loading;
  bool get sending => _sending;
  String? get error => _error;
  String? get selectedLabel => _selectedLabel;

  Future<void> selectProtocol(int protocolId, {String? label}) async {
    _loading = true;
    _error = null;
    _protocol = null;
    _selectedLabel = label;
    _state.clear();
    _notify();
    try {
      final view = await catalog.readProtocolView(protocolId);
      if (view == null) {
        throw StateError('Protocol $protocolId was not found.');
      }
      _protocol = view;
      for (final entry in view.states) {
        final raw =
            entry.protocolState.currentValue ??
            entry.protocolState.defaultValue;
        if (raw == null) continue;
        try {
          _state[entry.state.code] = jsonDecode(raw);
        } catch (_) {
          _state[entry.state.code] = raw;
        }
      }
      _loading = false;
      _notify();
    } catch (error) {
      _loading = false;
      _selectedLabel = null;
      _error = 'Could not load this remote.';
      _notify();
    }
  }

  Future<void> setStateValue(String key, Object? value) async {
    final protocol = _protocol;
    if (protocol == null || _sending) return;
    final previous = Map<String, Object?>.of(_state);
    _state[key] = value;
    _sending = true;
    _error = null;
    _notify();
    try {
      await device.sendStatefulCommand(
        protocol.protocol.id,
        Map<String, Object?>.of(_state),
      );
      _sending = false;
      _notify();
    } catch (error) {
      _state
        ..clear()
        ..addAll(previous);
      _sending = false;
      _error = 'Could not send the command. Please try again.';
      _notify();
    }
  }

  Future<void> triggerAction(String key) async {
    final protocol = _protocol;
    if (protocol == null || _sending) return;
    final previous = Map<String, Object?>.of(_state);
    _state[key] = true;
    _sending = true;
    _error = null;
    _notify();
    try {
      await device.sendStatefulCommand(
        protocol.protocol.id,
        Map<String, Object?>.of(_state),
      );
      _state[key] = previous[key] ?? false;
      _sending = false;
      _notify();
    } catch (error) {
      _state
        ..clear()
        ..addAll(previous);
      _sending = false;
      _error = 'Could not send the command. Please try again.';
      _notify();
    }
  }

  Future<void> sendButton(String button) async {
    final protocol = _protocol;
    if (protocol == null || _sending) return;
    _sending = true;
    _error = null;
    _notify();
    try {
      await device.sendStatelessCommand(protocol.protocol.id, button);
      _sending = false;
      _notify();
    } catch (error) {
      _sending = false;
      _error = 'Could not send the command. Please try again.';
      _notify();
    }
  }

  void clearError() {
    if (_error == null) return;
    _error = null;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
