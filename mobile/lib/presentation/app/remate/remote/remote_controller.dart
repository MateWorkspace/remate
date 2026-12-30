import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../../application/remate/catalog/usecase.dart';
import '../../../../application/remate/device/usecase.dart';
import '../../../../domain/models/remate/protocol_view.dart';

final class RemoteController extends ChangeNotifier {
  RemoteController({required this.catalog, required this.device});

  final CatalogUsecase catalog;
  final DeviceUsecase device;

  static const _connectionPollInterval = Duration(seconds: 2);

  ProtocolView? _protocol;
  final Map<String, Object?> _state = {};
  bool _loading = false;
  bool _sending = false;
  bool _disconnecting = false;
  String? _error;
  int _errorSerial = 0;
  String? _selectedLabel;
  String? _selectedFamilySlug;
  Timer? _connectionTimer;
  bool _watchingConnection = false;
  bool _intentionalDisconnect = false;
  bool _disconnectedUnexpectedly = false;
  int _disconnectSerial = 0;
  bool _disposed = false;

  ProtocolView? get protocol => _protocol;
  Map<String, Object?> get state => Map.unmodifiable(_state);
  bool get loading => _loading;
  bool get sending => _sending;
  bool get disconnecting => _disconnecting;
  String? get error => _error;
  int get errorSerial => _errorSerial;
  String? get selectedLabel => _selectedLabel;
  String? get selectedFamilySlug => _selectedFamilySlug;
  int get disconnectSerial => _disconnectSerial;

  Future<void> selectProtocol(
    int protocolId, {
    String? label,
    String? familySlug,
  }) async {
    _loading = true;
    _error = null;
    _protocol = null;
    _selectedLabel = label;
    _selectedFamilySlug = familySlug;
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
      _selectedFamilySlug = null;
      _setError('Could not load this remote.');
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
      _setError('Could not send the command. Please try again.');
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
      _setError('Could not send the command. Please try again.');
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
      _setError('Could not send the command. Please try again.');
    }
  }

  void startConnectionWatch() {
    if (_disposed ||
        _watchingConnection ||
        _intentionalDisconnect ||
        _disconnectedUnexpectedly) {
      return;
    }
    _watchingConnection = true;
    _connectionTimer = Timer.periodic(
      _connectionPollInterval,
      (_) => _checkConnection(),
    );
  }

  Future<bool> disconnect() async {
    if (_disconnecting) return false;
    _disconnecting = true;
    _intentionalDisconnect = true;
    _stopConnectionWatch();
    _notify();
    try {
      await device.disconnect();
      _disconnecting = false;
      return true;
    } catch (error) {
      _disconnecting = false;
      _intentionalDisconnect = false;
      _setError('Could not disconnect. Please try again.');
      if (!_disconnectedUnexpectedly) startConnectionWatch();
      return false;
    }
  }

  void _checkConnection() {
    if (_disposed || _intentionalDisconnect || _disconnectedUnexpectedly) {
      return;
    }
    bool connected;
    try {
      connected = device.isConnected();
    } catch (_) {
      connected = false;
    }
    if (connected) return;
    _disconnectedUnexpectedly = true;
    _stopConnectionWatch();
    _disconnectSerial++;
    _notify();
  }

  void _stopConnectionWatch() {
    _connectionTimer?.cancel();
    _connectionTimer = null;
    _watchingConnection = false;
  }

  void _setError(String message) {
    _error = message;
    _errorSerial++;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _stopConnectionWatch();
    super.dispose();
  }
}
