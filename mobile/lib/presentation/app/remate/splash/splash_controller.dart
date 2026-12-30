import 'package:flutter/foundation.dart';

import '../../../../application/migration/apply/usecase.dart';
import '../../../../application/remate/device/usecase.dart';

final class SplashController extends ChangeNotifier {
  SplashController(this._applyMigration, this._device);

  final ApplyMigrationUsecase _applyMigration;
  final DeviceUsecase _device;

  bool _loading = true;
  bool _ready = false;
  String? _error;
  bool _disposed = false;

  bool get loading => _loading;
  bool get ready => _ready;
  String? get error => _error;

  Future<void> initialize() async {
    _loading = true;
    _ready = false;
    _error = null;
    _notify();
    try {
      await _applyMigration.apply();
      await _device.prepareBluetooth();
      if (_disposed) return;
      _loading = false;
      _ready = true;
      _notify();
    } catch (error) {
      if (_disposed) return;
      _loading = false;
      _error = 'Could not prepare Remate. Please try again.';
      _notify();
    }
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
