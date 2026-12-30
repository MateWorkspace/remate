import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../application/remate/device/usecase.dart';
import '../../../../domain/models/remate/scanned_device.dart';

final class ConnectionController extends ChangeNotifier {
  ConnectionController(this._device);

  final DeviceUsecase _device;

  final List<ScannedDevice> _devices = [];
  StreamSubscription<List<ScannedDevice>>? _subscription;
  ScannedDevice? _selected;
  bool _scanning = true;
  bool _connecting = false;
  String? _error;
  int _errorSerial = 0;
  bool _disposed = false;

  List<ScannedDevice> get devices => List.unmodifiable(_devices);
  ScannedDevice? get selected => _selected;
  bool get scanning => _scanning;
  bool get connecting => _connecting;
  String? get error => _error;
  int get errorSerial => _errorSerial;
  bool get canContinue => _selected != null && !_connecting;

  void start() {
    _subscription?.cancel();
    _scanning = true;
    _error = null;
    _notify();
    _subscription = _device.scanDevices().listen(
      _onDevices,
      onError: (Object error) {
        _scanning = false;
        _error = 'Unable to scan for nearby remotes.';
        _errorSerial++;
        _notify();
      },
      onDone: () {
        _scanning = false;
        _notify();
      },
      cancelOnError: false,
    );
  }

  void _onDevices(List<ScannedDevice> scanned) {
    final byId = <String, ScannedDevice>{};
    for (final device in scanned) {
      if (!device.name.startsWith('remate-')) continue;
      byId[device.id] = device;
    }
    _devices
      ..clear()
      ..addAll(byId.values)
      ..sort((a, b) => _suffix(a).compareTo(_suffix(b)));
    if (_selected != null && !byId.containsKey(_selected!.id)) {
      _selected = null;
    }
    _scanning = false;
    _error = null;
    _notify();
  }

  String _suffix(ScannedDevice device) =>
      device.name.substring('remate-'.length);

  void select(ScannedDevice device) {
    if (_connecting) return;
    _selected = device;
    _notify();
  }

  Future<bool> connectSelected() async {
    final selected = _selected;
    if (selected == null || _connecting) return false;
    _connecting = true;
    _error = null;
    _notify();
    try {
      await _device.connect(selected.id);
      _connecting = false;
      _notify();
      return true;
    } catch (error) {
      _connecting = false;
      _error = 'Could not connect to this remate. Please try again.';
      _errorSerial++;
      _notify();
      return false;
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    super.dispose();
  }
}
